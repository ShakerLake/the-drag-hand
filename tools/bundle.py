from pathlib import Path
import base64,gzip,json
D=Path('build/web')
html=(D/'index.html').read_text()
def enc(data):return base64.b64encode(data).decode()
for n in ('index.png','index.icon.png','index.apple-touch-icon.png'):
 html=html.replace('"'+n+'"','"data:image/png;base64,'+enc((D/n).read_bytes())+'"')
js=(D/'index.js').read_text()
for n in ['.audio.worklet.js','.audio.position.worklet.js']:
 js=js.replace('return `${loadPath}'+n+'`;',"return 'data:text/javascript;base64,"+enc((D/('index'+n)).read_bytes())+"';")
js=js.replace('if("serviceWorker"in navigator)','if(location.protocol==="https:"&&"serviceWorker"in navigator)')
payload={p.name:enc(gzip.compress(p.read_bytes(),compresslevel=5)) for p in (D/'index.pck',D/'index.wasm')}
pre='''<script>
const packed='''+json.dumps(payload)+''';
const originalFetch=window.fetch.bind(window);
window.fetch=async function(url,...args){
 const n=String(url).split('/').pop();
 if(!Object.hasOwn(packed,n))return originalFetch(url,...args);
 const raw=atob(packed[n]), b=new Uint8Array(raw.length);
 for(let i=0;i<raw.length;i++)b[i]=raw.charCodeAt(i);
 const stream=new Blob([b]).stream().pipeThrough(new DecompressionStream("gzip"));
 return new Response(stream,{headers:{"Content-Type":n.endsWith("wasm")?"application/wasm":"application/octet-stream"}});
};
</script>'''
html=html.replace('<script src="index.js"></script>',pre+'<script>'+js+'</script>')
html=html.replace('#19111a','#24192a').replace('<progress id="status-progress">','<div style="font:bold 20px Georgia;color:#ffdf97">The Drag Hand · Saddling up…</div><progress style="accent-color:#ffbc4b" id="status-progress">')
html=html.replace('initial-scale=1.0','initial-scale=1.0, viewport-fit=contain').replace('</style>','@media (orientation:portrait){body:after{content:"Turn your phone sideways for the trail";position:fixed;bottom:9%;width:100%;text-align:center;color:#ffda90;font:16px Georgia;pointer-events:none}}canvas{touch-action:none}</style>')
Path('The-Drag-Hand.html').write_text(html)
