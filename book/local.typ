#let ink=rgb("0b2636")
#let teal=rgb("00655f")
#let rust=rgb("a33b0b")
#let sans="Avenir Next"
#let rule()=line(length:100%,stroke:0.6pt+rgb("abcac5"))
#set document(title:"$title$",author:"Alexy Khrabrov")
#set page(width:528pt,height:792pt,margin:(x:49pt,top:58pt,bottom:55pt),
 header:[#set text(font:sans,size:8pt,tracking:1pt,weight:"bold",fill:teal)
 AnTT EATS LEAN #h(1fr) $edition$ EDITION
 #v(-4pt)
 #rule()],
 footer:[#rule()
 #v(-3pt)
 #set text(font:sans,size:8.5pt,fill:ink)
 #link("https://firstpair.press/")[First Pair Press] #h(1fr) #context counter(page).display("1")])
#set text(font:("STIX Two Text","STIX Two Math"),size:11.4pt,fill:ink,lang:"en")
#set par(leading:.53em,spacing:.84em)
#show link: set text(fill:teal)
#show heading: set text(font:sans,weight:"bold",fill:ink)
#show heading.where(level:1): it => {
 pagebreak(weak:true)
 set text(size:22pt)
 it
}
#show heading.where(level:2): set text(size:15pt,fill:teal)
#show heading.where(level:3): set text(size:13pt,fill:rust)
#show raw: set text(font:("Menlo","STIX Two Math","Apple Symbols"),size:9pt,fill:teal)
#show raw.where(block:true): it => block(width:100%,inset:8pt,fill:rgb("edf5f3"),stroke:(left:2pt+teal),breakable:false)[#set par(leading:.44em);#set text(size:8.4pt,fill:ink);#it]
#show quote.where(block:true): it => block(width:100%,inset:10pt,fill:rgb("fff3e2"),stroke:(left:2pt+rust),breakable:false)[#it.body]
#show figure: set image(width:63%)
#set table(inset:6pt,stroke:none,fill:(x,y)=>if y==0 {ink} else if calc.odd(y){rgb("edf6f5")} else {rgb("faf9f4")})
#show table: set text(font:sans,size:9.6pt)
#show table.cell.where(y:0): set text(fill:white,weight:"bold")
#page(margin:0pt,header:none,footer:none,background:image("/cover/antt-eats-lean-cover.png",width:100%,height:100%))[]
#outline(depth:1)
$body$
