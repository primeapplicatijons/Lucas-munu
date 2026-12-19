export function normalizePix(raw){
  const v=String(raw||'').trim();
  if(!v||v.length>77)return '';
  if(/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(v))return v.toLowerCase();
  if(/^[A-Za-z0-9.!#$%&'*+/=?^_\x60{|}~-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+$/.test(v))return v.toLowerCase();
  if(/^\+[0-9 ()-]+$/.test(v)){const n=v.replace(/[ ()-]/g,'');return /^\+[1-9]\d{7,14}$/.test(n)?n:'';}
  if(!/^[\d(). /-]+$/.test(v))return '';
  const digits=v.replace(/\D/g,'');
  function cpf(x){if(x.length!==11||/^(\d)\1+$/.test(x))return false;for(let n=9;n<=10;n++){let sum=0;for(let i=0;i<n;i++)sum+=Number(x[i])*(n+1-i);if(((sum*10)%11)%10!==Number(x[n]))return false;}return true;}
  function cnpj(x){if(x.length!==14||/^(\d)\1+$/.test(x))return false;for(let n=12;n<=13;n++){let sum=0,w=2;for(let i=n-1;i>=0;i--){sum+=Number(x[i])*w;w=w===9?2:w+1;}const rem=sum%11;if((rem<2?0:11-rem)!==Number(x[n]))return false;}return true;}
  if(v.includes('/')||digits.length===14)return cnpj(digits)?digits:'';
  if(v.includes('.')||cpf(digits))return cpf(digits)?digits:'';
  if(/^\(\d{2}\)/.test(v)&&/^[1-9]\d[2-9]\d{7,8}$/.test(digits))return '+55'+digits;
  if(/^[1-9]\d[2-9]\d{7}$/.test(digits)||/^[1-9]\d9\d{8}$/.test(digits))return '+55'+digits;
  return '';
}