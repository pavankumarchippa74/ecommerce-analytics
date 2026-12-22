const el = id => document.getElementById(id);
const titles = ["Overview", "Sales", "Customers", "Products", "Delivery"];
titles.forEach((name,i) => {
  const tab = document.createElement("button");
  tab.textContent = name;
  tab.onclick = () => {
    for (const b of el("tabs").children) b.setAttribute("aria-pressed", b === tab);
    el("full").href = el("preview").src = "view"+i+".png";
    el("preview").alt = name+" dashboard in Streamlit";
  };
  el("tabs").append(tab);
});
el("tabs").firstChild.click();

const count = n => n.toLocaleString("en-US");
const money = n => "R$ "+(n/100).toLocaleString("en-US",{minimumFractionDigits:2,maximumFractionDigits:2});
const pct = (n,d) => d ? (100*n/d).toFixed(2)+"%" : "—";
function setup({orders,items,payments}) {
  const filters = ["year","state","category"];
  function options(id,values) {
    for (const value of [...new Set(values)].sort()) el(id).add(new Option(value,value));
  }
  options("year",orders.data.map(o=>o[1].slice(0,4)));
  options("state",orders.data.map(o=>o[3]));
  options("category",items.data.map(i=>i[1]));
  function render() {
    const [year,state,cat] = filters.map(id=>el(id).value);
    const mode = el("mode").selectedIndex;
    const lines = items.data.filter(i=>!cat || i[1]===cat);
    const ids = new Set(lines.map(i=>i[0]));
    const all = orders.data.filter(o=>o[1].startsWith(year) && (!state || state===o[3]) && (!cat || ids.has(o[0])));
    const delivered = new Map(all.filter(o=>o[4]==="delivered").map(o=>[o[0],o]));
    const totals = new Map(), buyers = new Map();
    const add = (map,k,n=1)=>map.set(k,(map.get(k)||0)+n);
    let revenue=0, ontime=0, known=0, units=0;
    for(const [id,category,price] of lines) {
      const o=delivered.get(id);
      if(!o) continue;
      revenue+=price;
      units++;
      if(mode<3) add(totals,[o[1],o[3],category][mode],price);
    }
    for(const o of delivered.values()) {
      add(buyers,o[2]);
      if(o[5]==="On Time") ontime++;
      if(["On Time","Late"].includes(o[5])) known++;
      if(mode===4) add(totals,o[5]);
    }
    const repeat=[...buyers.values()].filter(n=>n>1).length;
    if(mode===3) for(const n of buyers.values()) add(totals,n+" order"+(n===1?"":"s"));
    if(mode===5) for(const [id,method,value] of payments.data) if(delivered.has(id)) add(totals,method,value);
    el("cards").replaceChildren();
    for(const [key,value] of Object.entries({"Revenue":money(revenue),"Orders":count(all.length),"Buyers":count(buyers.size),"Units sold":count(units),"Delivered":count(delivered.size),"Repeat buyers":pct(repeat,buyers.size),"On time":pct(ontime,known),"Cancelled":pct(all.filter(o=>o[4]==="canceled").length,all.length)})) {
      const card=document.createElement("article"), b=document.createElement("strong");
      b.textContent=value;
      card.append(key,b);
      el("cards").append(card);
    }
    let rows=[...totals].sort((a,b)=>mode ? b[1]-a[1] : a[0].localeCompare(b[0]));
    if(mode===1 || mode===2) rows=rows.slice(0,10);
    const peak=Math.max(1,...rows.map(r=>r[1]));
    el("heading").textContent=rows.length ? el("mode").selectedOptions[0].text : "No matching observations";
    el("bars").replaceChildren();
    for(const [name,n] of rows) {
      const row=document.createElement("div"), bar=document.createElement("i");
      bar.style.width=100*n/peak+"%";
      row.append(name+" · "+([3,4].includes(mode)?count(n):money(n)),bar);
      el("bars").append(row);
    }
  }
  for(const id of [...filters,"mode"]) el(id).onchange=render;
  el("reset").onclick=()=>{for(const id of filters) el(id).value=""; render()};
  render();
}
async function start(){
  const response=await fetch("snapshot.json.gz");
  const bytes=new Uint8Array(await response.arrayBuffer());
  const blob=new Blob([bytes]);
  const body=bytes[0]===31 ? blob.stream().pipeThrough(new DecompressionStream("gzip")) : blob;
  setup(await new Response(body).json());
}
start().catch(()=>el("cards").textContent="Data unavailable. Reload in a current browser.");
