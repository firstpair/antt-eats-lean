from pathlib import Path
import base64, re, json, subprocess as sp, os, sys, zipfile
os.chdir(Path(__file__).resolve().parent.parent)
def run(*c): sp.run(list(map(str,c)),check=True)
def read(p): return Path(p).read_text()
files={'lean':'examples/Courier.lean','antt':'examples/src/Lib.antt'}
parts={lang:dict(re.findall(r'^-- @(\w+)\n(.*?)(?=^-- @|\Z)',read(path),re.M|re.S)) for lang,path in files.items()}
scenes={k:s.strip().split('\n---\n') for k,s in re.findall(r'^## (\d+)\n(.*?)(?=^## |\Z)',read('book/dudley.md'),re.M|re.S)}
assert len(scenes)==11 and all(len(v)==2 for v in scenes.values())
q=chr(96)*3
def code(tag,body): return q+tag+'\n'+body.strip()+'\n'+q
def quote(s): return '\n'.join('> '+l for l in s.strip().splitlines())
quick="""| Task | Lean 4 | AnTT |
|---|---|---|
| Identity proof | `rfl` | `refl` |
| Reverse | `h.symm` | `sym h` |
| Compose | `p.trans q` | `p ∙ q` |
| Apply a function | `congrArg f p` | `ap f p` |
| Pointwise to function | `funext h` | `fun_ext h` |
| Transport | `p ▸ x` | `subst P p x` |
| Rewrite a goal | `rw [p]` | `rw p t` |
| Controlled simplification | `simp only [h]` | `simp h` |
| One anonymous function | `fun x => e` | `λ x. e` |
| Inductive step | `ih` | Recursive call |
| First component | `p.1` | `p.0` |
| Second component | `p.2` | `p.1` |"""
for edition in ['original','dudley']:
    if '--prepare' in sys.argv and sys.argv[-1]!=edition: continue
    dud=edition=='dudley'
    name='antt-eats-lean'+('-dudley' if dud else '')
    dist=Path('dudley/dist' if dud else 'dist')
    work=Path('build')/edition
    for folder in [dist,work]: folder.mkdir(exist_ok=True,parents=True)
    seen=set()
    def block(m):
        lang,key=m.groups()
        def one(l):
            seen.add((l,key))
            return '**'+('Lean' if l=='lean' else 'AnTT')+'**\n\n'+code('text',parts[l][key])
        return '\n\n'.join(one(l) for l in (['lean','antt'] if lang=='pair' else [lang]))
    chapters=[]
    for path in sorted(Path('book').glob('[0-9][0-9].md')):
        text=read(path).replace('@R@','https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56')
        for i,k in enumerate(['opening','dialogue']):
            scene=quote(scenes[path.stem][i]) if dud and path.stem in scenes else ''
            if dud and path.stem=='01' and i==0: scene=read('book/portrait.md')+'\n'+scene
            text=text.replace('{{'+k+'}}',scene)
        text=text.replace('{{project}}',code('json',json.dumps(json.loads(read('examples/antt-project.json')),indent=2,ensure_ascii=False))).replace('{{quick}}',quick)
        text=re.sub(r'\{\{(pair|lean|antt):(\w+)\}\}',block,text)
        assert '{{' not in text
        chapters.append(text.strip())
    assert len(chapters)==12 and seen=={(l,k) for l in parts for k in parts[l]}
    book=work/'book.md'
    book.write_text('\n\n'.join(chapters)+'\n')
    if '--prepare' in sys.argv: continue
    cover=Path('cover/antt-eats-lean-cover.png')
    meta=work/'meta.json'
    meta.write_text(json.dumps(dict(title='AnTT Eats Lean',subtitle='Formal Verification with AnTT and Lean · '+edition.title()+' Edition',author=['Alexy Khrabrov'],lang='en-US',edition=edition.upper(),jacket=edition,publisher='First Pair Press')))
    args=['pandoc',book,'-f','gfm','--metadata-file',meta,'--standalone','--wrap=none']
    out=dist/name
    run(*args,'-t','typst','--template=book/local.typ','-o',work/'book.typ')
    typ=work/'book.typ'
    body=read(typ).replace('#box(image("cover/dudley-cafe.png",', '#align(center,image("/cover/dudley-cafe.png",width:57%,')
    for tag in ('Lean','AnTT'):
        body=body.replace('#strong['+tag+']\n','#block(sticky:true,below:4pt)[#text(font:sans,size:9pt,fill:teal,weight:"bold")['+tag+']]\n')
    breaks=['When the cargo depends','Does the distinction matter','The review that'] if dud else ['The cheapest proof','Deliver the promise','One last trap','Keep beside']
    for h in breaks:
        body=body.replace('\n== '+h,'\n#pagebreak(weak:true)\n== '+h)
    typ.write_text(body)
    run('typst','compile','--root','.',work/'book.typ',out.with_suffix('.pdf'))
    run(*args,'--toc','--toc-depth=2','--embed-resources','--css=book/reader.css','-o',out.with_suffix('.html'))
    html=out.with_suffix('.html')
    jacket='<img class="jacket" alt="" src="data:image/png;base64,'+base64.b64encode(cover.read_bytes()).decode()+'"/>'
    html.write_text(read(html).replace('<header id="title-block-header">','<header id="title-block-header">'+jacket).replace('<title>AnTT Eats Lean</title>','<title>AnTT Eats Lean · '+edition.title()+' Edition</title>'))
    run(*args,'-M','title=AnTT Eats Lean · '+edition.title()+' Edition','--toc','--toc-depth=2','--css=book/epub.css','--epub-cover-image',cover,'-o',out.with_suffix('.epub'))
    assert zipfile.ZipFile(out.with_suffix('.epub')).testzip() is None
    out.with_suffix('.md').write_text(book.read_text().replace('](cover/dudley-cafe.png)','](../../cover/dudley-cafe.png)'))
    print(name,len(book.read_text().split()),'words including listings')
