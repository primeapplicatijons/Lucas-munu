import {createHash,randomBytes} from 'node:crypto';
const endpoint=(process.env.SUPABASE_URL||'').replace(/\/+$/,'');
const publicKey=process.env.SUPABASE_ANON_KEY||'';
const adminKey=process.env.SUPABASE_SERVICE_ROLE_KEY||'';
export const configured=/^https:\/\/[a-z0-9-]+\.supabase\.co$/.test(endpoint)&&Boolean(publicKey)&&Boolean(adminKey);
export const providers=(process.env.AUTH_PROVIDERS||'').split(',').map(x=>x.trim()).filter(x=>x==='google');
export const origin='https://ruck-ia-support-2.onrender.com';
export function verifier(){return randomBytes(32).toString('base64url');}
function challenge(v){return createHash('sha256').update(v).digest('base64url');}
export function oauthUrl(provider,v){const u=new URL(endpoint+'/auth/v1/authorize');u.search=new URLSearchParams({provider,redirect_to:origin+'/auth/callback',code_challenge:challenge(v),code_challenge_method:'s256'});return u.href;}
export async function authRequest(path,body,token,method){if(!configured)throw Error('Auth indisponível');const r=await fetch(endpoint+'/auth/v1/'+path,{method:method||(body?'POST':'GET'),headers:{apikey:publicKey,'Content-Type':'application/json',Authorization:'Bearer '+(token||publicKey)},body:body?JSON.stringify(body):undefined,signal:AbortSignal.timeout(8000)});if(!r.ok)throw Error('Não foi possível autenticar');if(r.status===204)return {};const content=await r.text();return content?JSON.parse(content):{};}
export function emailSignup(email,password,v){return authRequest('signup?redirect_to='+encodeURIComponent(origin+'/auth/callback'),{email,password,code_challenge:challenge(v),code_challenge_method:'s256'});}
export async function recordLogin(user){if(!configured||!adminKey||!/^[0-9a-f-]{36}$/i.test(user?.id||''))return;const r=await fetch(endpoint+'/rest/v1/member_logins?on_conflict=user_id',{method:'POST',headers:{apikey:adminKey,Authorization:'Bearer '+adminKey,'Content-Type':'application/json',Prefer:'resolution=merge-duplicates,return=minimal'},body:JSON.stringify({user_id:user.id,last_login:new Date().toISOString()}),signal:AbortSignal.timeout(5000)});if(!r.ok)throw Error('Registro indisponível');}
export async function stats(){const loginTracking=configured;const paymentTracking=configured&&process.env.PAYMENT_VERIFICATION_ENABLED==='true';async function count(table){try{const r=await fetch(endpoint+'/rest/v1/'+table+'?select=user_id',{method:'HEAD',headers:{apikey:adminKey,Authorization:'Bearer '+adminKey,Prefer:'count=exact',Range:'0-0'},signal:AbortSignal.timeout(5000)});const v=r.headers.get('content-range')?.split('/')[1];return r.ok&&/^\d+$/.test(v||'')?Number(v):null;}catch{return null;}}const [members,supporters]=await Promise.all([loginTracking?count('member_logins'):0,paymentTracking?count('verified_supporters'):0]);return {members,supporters,loginTracking,paymentTracking};}

export function recoveryRequest(email,v){return authRequest('recover?redirect_to='+encodeURIComponent(origin+'/auth/recovery-callback'),{email,code_challenge:challenge(v),code_challenge_method:'s256'});}
export function updatePassword(token,password){return authRequest('user',{password},token,'PUT');}
