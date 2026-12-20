"""Validate the paired editions offline."""
from pathlib import Path
import os,re,subprocess as sp,zipfile,xml.etree.ElementTree as ET,posixpath
from urllib.parse import urlsplit,unquote
os.chdir(Path(__file__).resolve().parent.parent)
editions=[]
for dud in (False,True):
    stem=Path('dudley/dist/antt-eats-lean-dudley' if dud else 'dist/antt-eats-lean')
    md=(Path('build')/('dudley' if dud else 'original')/'book.md').read_text()
    html=stem.with_suffix('.html').read_text()
    assert '{{' not in md and '@R@' not in md
    assert len(re.findall(r'^# ',md,re.M))==12
    assert ('Meet Dudley.' in md)==dud
    assert len(re.findall(r'<h1 [^>]*id=',html))==12
    assert html.count('data:image/png;base64,')==1+int(dud)
    for target in re.findall('href="#([^"]+)"',html):
        assert 'id="'+target+'"' in html, target
    pdf=sp.check_output(['pdftotext','-layout',stem.with_suffix('.pdf'),'-']).decode()
    assert '�' not in pdf and '◌≡◌' in pdf and 'shortcut-safe' in pdf
    assert 'Sources and acknowledgments' in pdf
    assert ('Meet Dudley.' in pdf)==dud
    with zipfile.ZipFile(stem.with_suffix('.epub')) as z:
        assert z.testzip() is None
        assert z.read('mimetype')==b'application/epub+zip'
        assert b'background-color: #fff' in b''.join(z.read(f) for f in z.namelist() if f.endswith('.css'))
        for f in z.namelist():
            if f.endswith(('.xhtml','.opf','.ncx','.xml')):
                for e in ET.fromstring(z.read(f)).iter():
                    for attr in ('href','src'):
                        ref=urlsplit(e.get(attr,''))
                        if not ref.scheme and ref.path:
                            p=posixpath.normpath(posixpath.join(posixpath.dirname(f),unquote(ref.path)))
                            assert p in z.namelist(),(f,p)
    editions.append(re.findall(r'^\x60\x60\x60.*?^\x60\x60\x60',md,re.M|re.S))
    print(stem,pdf.count(chr(12)),'pages, 12 chapters, offline HTML and EPUB checks passed')
assert len(editions[0])>=40 and editions[0]==editions[1]
print(len(editions[0]),'matching code blocks')
