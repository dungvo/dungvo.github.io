// Use Node 20+ to exercise the embedded loader and compare both binaries.
const fs = require('node:fs');
const assert = require('node:assert/strict');
const path = require('node:path');
const vm = require('node:vm');
const [dir, output] = process.argv.slice(2);
const html = fs.readFileSync(output,'utf8');
const scripts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m=>m[1]);
for(const script of scripts) new vm.Script(script);
const loader = scripts.find(s=>s.startsWith('async function readChapterFile'));
assert.ok(loader && loader.includes('var Godot ='));
const document = {getElementById(id){
    return {textContent:html.split('id="'+id+'">')[1].split('</script>')[0],remove(){}};
}};
const read = vm.runInNewContext(loader.split('var Godot =')[0]+'\nreadChapterFile',
    {document,atob,Response,Blob,DecompressionStream});
(async()=>{
    for (const file of ['index.pck','index.wasm']){
        const response=await read(file);
        if(file.endsWith('.wasm')) await WebAssembly.compileStreaming(response.clone());
        assert.ok(Buffer.from(await response.arrayBuffer()).equals(fs.readFileSync(path.join(dir,file))));
        console.log(file,'OK');
    }
})().catch(e=>{ console.error(e);process.exitCode=1; });
