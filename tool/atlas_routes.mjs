// Inventory route entry points. Changes and imports are leads, not visual acceptance.
import {execFileSync} from 'node:child_process';
import {readFileSync} from 'node:fs';
const git=(...args)=>execFileSync('git',args,{encoding:'utf8'}).trim();
const router=readFileSync('lib/router/app_pages.dart','utf8');
const pages=[...router.matchAll(/GetPage\(\s*name:\s*['"]([^'"]+)['"],\s*page:\s*\(\)\s*=>\s*(?:const\s+)?(\w+)\(/g)];
if (!pages.length || pages.length!==[...router.matchAll(/\bGetPage\(/g)].length) throw Error('Unrecognized route registrations');
const entries=new Map();
const routes=new Set();
const changed=new Set(git('diff','--name-only','60a50b2','--','lib').split('\n'));
for(const path of git('ls-files','--','lib/pages','lib/atlas').split('\n')){
 if(!path.endsWith('.dart'))continue;
 const code=readFileSync(path,'utf8');
 for(const [,type] of code.matchAll(/\bclass\s+(\w+)\s+(?:extends|with|implements)\b/g)){
   const candidates=entries.get(type)??[];
   candidates.push({path,code});entries.set(type,candidates);
 }
}
let unresolved=0;
const totals={};
for(const [,route,type] of pages){
 if(routes.has(route))throw Error('Duplicate route '+route);
 routes.add(route);
 const candidates=entries.get(type)??[];
 const entry=candidates.length===1?candidates[0]:null;
 const status=!entry?'unresolved':entry.code.includes('package:PiliPlus/atlas/')?'atlas-import':changed.has(entry.path)?'entry-edited':'entry-unchanged';
 if(!entry)unresolved++;
 totals[status]=(totals[status]??0)+1;
 if(!process.argv.includes('--summary')||!entry)console.log([route,type,status,entry?.path??''].join('\t'));
}
console.log(JSON.stringify({registered:pages.length,...totals}));
if(unresolved)process.exitCode=1;
