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
export function parseCents(value){if(typeof value!=='string'||!/^\d{1,6}(?:\.\d{1,2})?$/.test(value))return null;const [r,c='']=value.split('.');const n=Number(r)*100+Number(c.padEnd(2,'0'));return n>=100&&n<=10000000?n:null;}
function field(id,value){const n=Buffer.byteLength(value,'utf8');if(n>99)throw Error('Campo Pix muito longo');return id+String(n).padStart(2,'0')+value;}
function label(v,n){return String(v||'').normalize('NFD').replace(/[\u0300-\u036f]/g,'').toUpperCase().replace(/[^A-Z0-9 .-]/g,'').trim().slice(0,n);}
export function crc16(data){let crc=0xffff;for(const b of Buffer.from(data,'utf8')){crc^=b<<8;for(let j=0;j<8;j++)crc=((crc&0x8000)?(crc<<1)^0x1021:crc<<1)&0xffff;}return crc.toString(16).toUpperCase().padStart(4,'0');}
export function pixCode(key,cents,name,city){key=normalizePix(key);name=label(name,25);city=label(city,15);if(!key||!name||!city||!Number.isSafeInteger(cents)||cents<100||cents>10000000)throw Error('Dados Pix inválidos');const amount=Math.floor(cents/100)+'.'+String(cents%100).padStart(2,'0');const body=field('00','01')+field('26',field('00','br.gov.bcb.pix')+field('01',key))+field('52','0000')+field('53','986')+field('54',amount)+field('58','BR')+field('59',name)+field('60',city)+field('62',field('05','***'))+'6304';return body+crc16(body);}
