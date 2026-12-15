/* Pure graph analysis. No runtime claims; all impact paths are static candidates. */
(function(root,factory){const api=factory();if(typeof module==="object"&&module.exports)module.exports=api;else root.ArchitectureGraph=api;})(typeof globalThis!=="undefined"?globalThis:this,function(){
"use strict";
const str=x=>String(x??"");
const endpoint=x=>str(x&&typeof x==="object"?x.id:x);
function graph(raw,meta={}){
 if(!Array.isArray(raw?.nodes)||!Array.isArray(raw.links??raw.edges))throw Error("Invalid Graphify JSON");
 const pathOf=n=>{let p=str(n.source_file??n.file??n.path??"").replace(/\\/g,"/");const inline=p.indexOf("__inline__/");if(inline>=0){const key=p.slice(inline);return meta.inline_scripts?.[key]?.source??key.replace(/^__inline__\//,"").replace(/\.script-\d+\.js$/,"");}return p.replace(/^.*?\/graphify-stage\//,"").replace(/^.*?\/apps\/ai-studio\//,"").replace(/^\.\//,"");};
 const nodes=new Map();for(const n of raw.nodes){if(n?.id==null)continue;const id=str(n.id);nodes.set(id,{id,label:str(n.label??n.name??id),file:pathOf(n),kind:str(n.type??n.kind??n.file_type??""),community:str(n.community??n.community_id??"unassigned"),line:str(n.source_location??n.line??"")});}
 const incoming=new Map(),outgoing=new Map(),adj=new Map();for(const id of nodes.keys()){incoming.set(id,[]);outgoing.set(id,[]);adj.set(id,[]);}
 const edges=[];for(const e of raw.links??raw.edges){if(!e)continue;const source=endpoint(e.source),target=endpoint(e.target);if(!nodes.has(source)||!nodes.has(target))continue;const edge={source,target,relation:str(e.relation??e.type??"link"),confidence:str(e.confidence??"unknown")};edges.push(edge);outgoing.get(source).push(edge);incoming.get(target).push(edge);adj.get(source).push(edge);if(source!==target)adj.get(target).push(edge);}
 if(!nodes.size)throw Error("Graph contains no valid nodes");
 const stats=Array.from(nodes.values(),n=>({...n,in:incoming.get(n.id).length,out:outgoing.get(n.id).length,degree:adj.get(n.id).length})).sort((a,b)=>b.degree-a.degree||a.label.localeCompare(b.label));
 return {nodes,edges,incoming,outgoing,adj,stats,meta};
}
function traverse(g,start,direction="incoming",depth=2,limit=500){
 if(!g.nodes.has(start))return [];const seen=new Set([start]),queue=[{id:start,depth:0}],results=[];
 for(let i=0;i<queue.length&&results.length<limit;i++){const item=queue[i];if(item.depth>=depth)continue;const list=direction==="both"?g.adj.get(item.id):direction==="outgoing"?g.outgoing.get(item.id):g.incoming.get(item.id);
 for(const e of list){const id=e.source===item.id?e.target:e.source;if(seen.has(id))continue;seen.add(id);const result={id,depth:item.depth+1,via:item.id,relation:e.relation,confidence:e.confidence};results.push(result);queue.push(result);if(results.length>=limit)break;}}
 return results;
}
function debt(g){
 // Relative signals, not estimated effort or confirmed defects.
 const sorted=g.stats.map(n=>n.degree).sort((a,b)=>a-b),threshold=Math.max(4,sorted[Math.floor((sorted.length-1)*.9)]??4);
 const cross=new Map();for(const e of g.edges){const a=g.nodes.get(e.source),b=g.nodes.get(e.target);if(a.file&&b.file&&a.file!==b.file){cross.set(a.id,(cross.get(a.id)??0)+1);if(a.id!==b.id)cross.set(b.id,(cross.get(b.id)??0)+1);}}
 const risks=g.stats.map(n=>({...n,cross:cross.get(n.id)??0,flags:[...(n.degree>=threshold?["High connectivity"]:[]),...(n.in>=4?["Many incoming links"]:[]),...(n.out>=4?["Many outgoing links"]:[]),...((cross.get(n.id)??0)>=4?["Cross-file coupling"]:[])]})).filter(n=>n.flags.length);
 const files=new Map();for(const n of risks){const key=n.file||"(unknown source)";const f=files.get(key)??{file:key,signals:0,nodes:0,maxDegree:0};f.signals+=n.flags.length;f.nodes++;f.maxDegree=Math.max(f.maxDegree,n.degree);files.set(key,f);}
 return {threshold,risks,files:[...files.values()].sort((a,b)=>b.signals-a.signals||b.maxDegree-a.maxDegree),isolated:g.stats.filter(n=>n.degree===0).length};
}
function identity(n){return JSON.stringify([n.file,n.label,n.kind,n.id.replace(/^.*?\/graphify-stage\//,"").replace(/^.*?\/apps\/ai-studio\//,"")]);}
function diff(a,b){
 const before=new Map([...a.nodes.values()].map(n=>[identity(n),n])),after=new Map([...b.nodes.values()].map(n=>[identity(n),n]));
 const signature=(g,e)=>JSON.stringify([identity(g.nodes.get(e.source)),identity(g.nodes.get(e.target)),e.relation]);
 const oldE=new Set(a.edges.map(e=>signature(a,e))),newE=new Set(b.edges.map(e=>signature(b,e)));
 return {added:[...after].filter(([k])=>!before.has(k)).map(([,n])=>n),removed:[...before].filter(([k])=>!after.has(k)).map(([,n])=>n),addedEdges:[...newE].filter(k=>!oldE.has(k)).length,removedEdges:[...oldE].filter(k=>!newE.has(k)).length};
}
function context(g,id,depth=2){
 const n=g.nodes.get(id);if(!n)return "";const hits=traverse(g,id,"both",depth,40);
 return ["# Architecture context — AI Studio","Snapshot: "+str(g.meta.commit||"unknown"),"Generated: "+str(g.meta.generated_at||"unknown"),"Focus: "+n.label+" | "+n.file+" | "+n.id,"Static Graphify relationships; verify every relevant dependency against source. Graph can miss dynamic calls and inline cross-script links.","## Candidate dependencies",...hits.map(h=>"- "+g.nodes.get(h.id).label+" | "+g.nodes.get(h.id).file+" | depth "+h.depth+" | "+h.relation+" | "+h.confidence),"## Agent rules","1. Read source and existing tests before editing.","2. Reuse modules; avoid duplicate logic.","3. Verify actual call direction and runtime dependencies.","4. Run regression tests; update the graph after changes."].join("\n");
}
return {graph,traverse,debt,diff,context};
});
