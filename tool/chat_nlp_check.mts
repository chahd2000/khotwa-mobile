// Vérifie la compréhension du chatbot sur des questions types.
// Usage : node --experimental-strip-types tool/chat_nlp_check.mts "dernier rang EPT" "papiers cin"
// (CHAT_DATA = export JSON des tables specialties + chat_aliases)
import { understand, rankSpecialties } from "../supabase/functions/khotwa-chat/nlp.ts";
import fs from "node:fs";
const d = JSON.parse(fs.readFileSync(process.env.CHAT_DATA ?? "data.json","utf8"));
const tr=(v:any,l:string)=>v==null?"":typeof v==="string"?v:(v[l]??v.fr??"");
const specs=d.specs.map((s:any)=>({id:s.id,institutionId:s.institution_id,text:[tr(s.name,"fr"),tr(s.name,"ar"),tr(s.inst,"fr"),tr(s.inst,"ar"),tr(s.city,"fr"),tr(s.city,"ar")].join(" ")}));
const ORDER=["documents","orientation","news","resources","riasec","greeting"];
for (const q of process.argv.slice(2)) {
  const u=understand(q); let f=rankSpecialties(u.searchTokens,specs,d.aliases);
  if(!f.length&&u.sectionTokens.length&&(u.qtype||u.intentHits.orientation)) f=rankSpecialties([...u.searchTokens,...u.sectionTokens],specs,d.aliases);
  const sc:any={...u.intentHits}; sc.orientation=(sc.orientation??0)+(f.length?2:0)+(u.qtype?1:0);
  let best="help",b=0; for(const n of ORDER) if((sc[n]??0)>b){best=n;b=sc[n];}
  console.log(q.padEnd(42),"|",best,"|",u.qtype??"-","| doc",u.doc??"-","|",u.track??"",u.section??"","|",f.join(",").slice(0,90));
}
