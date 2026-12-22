// VIGIL - Interface de consultation des resultats Prolog.
// Aucun raisonnement de detection n'est effectue en JavaScript.
(() => {
    "use strict";
    const $ = id => document.getElementById(id);
    const data = window.VIGIL_DATA;
    const hasData = Array.isArray(data?.evenements) && Array.isArray(data?.analyses);
    const events = hasData ? data.evenements : [];
    const analyses = hasData ? data.analyses : [];
    const alerts = analyses.flatMap(a => (a.alertes || []).map(x => ({...x, ip:a.ip})))
        .map((a,i) => ({...a, key:String(i)}));
    const levels = ["critical","high","medium","low"];
    const colors = {critical:"#fb7185",high:"#fb923c",medium:"#fbbf24",low:"#34d399"};
    const titles = {dashboard:"Security overview",events:"Security events",alerts:"Threat alerts",
        investigation:"IP investigation",explainable:"Explainable AI"};
    const cap = v => {const s=String(v??""); return s.charAt(0).toUpperCase()+s.slice(1);};
    const make = (tag,text,cls="") => {const n=document.createElement(tag); if(text!==undefined)n.textContent=text; n.className=cls; return n;};
    const svg = (tag,attrs={},text) => {const n=document.createElementNS("http://www.w3.org/2000/svg",tag); Object.entries(attrs).forEach(([k,v])=>n.setAttribute(k,v)); if(text!==undefined)n.textContent=text; return n;};
    const icon = name => {const n=svg("svg",{class:"icon","aria-hidden":"true"}); n.append(svg("use",{href:"#icon-"+name}));return n;};
    const button = (text,cls,fn) => {const n=make("button",text,cls); n.type="button"; n.addEventListener("click",fn);return n;};
    const rank = a => levels.includes(a.gravite)?levels.indexOf(a.gravite):levels.length;
    const sorted = a => [...a].sort((x,y)=>rank(x)-rank(y));
    const severity = g => make("span",String(g).toUpperCase(),"severity "+g);
    const status = s => make("span",s==="suspecte"?"SUSPICIOUS":"NO ALERT","status-badge "+(s==="suspecte"?"suspicious":"normal"));
    function cell(row,value,cls="") {const n=make("td",undefined,cls);if(value instanceof Node)n.append(value);else n.textContent=value??"";row.append(n);}
    function emptyRow(table,message,columns) {const row=make("tr");const td=make("td",message,"muted text-center py-4");td.colSpan=columns;row.append(td);table.append(row);}
    function empty(container,message,name="search") {const n=make("div",undefined,"empty-state");const i=make("div",undefined,"empty-icon");i.append(icon(name));n.append(i,make("div",message));container.append(n);}

    // Navigation et menu mobile.
    function sidebar(open) {$('sidebar').classList.toggle('open',open);$('sidebar-overlay').hidden=!open;$('menu-toggle').setAttribute('aria-expanded',String(open));}
    function navigate(page) {if(!titles[page]||!$(page))return;document.querySelectorAll('.page').forEach(n=>n.hidden=n.id!==page);
        $('page-title').textContent=titles[page];$('breadcrumb').textContent=page==='explainable'?'Explainable AI':cap(page);
        document.querySelectorAll('.nav-link').forEach(n=>{const active=n.dataset.page===page;n.classList.toggle('active',active);if(active)n.setAttribute('aria-current','page');else n.removeAttribute('aria-current');});
        sidebar(false);window.scrollTo(0,0);}
    $('menu-toggle').addEventListener('click',()=>sidebar(!$('sidebar').classList.contains('open')));
    $('sidebar-overlay').addEventListener('click',()=>sidebar(false));
    document.addEventListener('keydown',e=>{if(e.key==='Escape')sidebar(false);});
    window.addEventListener('resize',()=>{if(window.innerWidth>=768)sidebar(false);});
    document.querySelectorAll('.nav-link').forEach(n=>n.addEventListener('click',()=>navigate(n.dataset.page)));
    document.querySelectorAll('[data-go]').forEach(n=>n.addEventListener('click',()=>n.dataset.go==='alerts'?openAlerts('all'):navigate(n.dataset.go)));
    $('refresh-data').addEventListener('click',()=>location.reload());

    // Statistiques et tableaux.
    function stats() {const n=alerts.filter(a=>a.gravite==='critical').length;
        [['total-events',events.length],['total-ips',analyses.length],['total-alerts',alerts.length],['critical-alerts',n]].forEach(([id,v])=>$(id).textContent=hasData?v:'--');
        $('nav-alert-count').textContent=alerts.length||'';$('ip-count-label').textContent=analyses.length+' addresses';
        $('data-notice').hidden=hasData;$('source-label').textContent=!hasData?'No data':data.mode==='interaction'?'Questionnaire':'Demo journal';}
    const investigate = ip => button('Investigate','table-action',()=>openInvestigation(ip));
    function renderIPs() {const t=$('ip-table');t.replaceChildren();analyses.forEach(a=>{const r=make('tr');cell(r,a.ip,'mono');cell(r,status(a.etat));cell(r,a.nombre_alertes);cell(r,investigate(a.ip));t.append(r);});if(!analyses.length)emptyRow(t,'No analyzed addresses.',4);}
    function renderEvents() {const t=$('events-table');t.replaceChildren();const q=$('event-search').value.trim().toLowerCase();
        const rows=events.filter(e=>[e.ip,e.heure,e.description,e.observation].join(' ').toLowerCase().includes(q));$('event-count').textContent=`${rows.length} / ${events.length} events`;
        rows.forEach(e=>{const r=make('tr');cell(r,e.heure,'mono');cell(r,e.ip,'mono');cell(r,cap(e.description));cell(r,investigate(e.ip));t.append(r);});if(!rows.length)emptyRow(t,'No matching events.',4);}
    function renderPriority() {const t=$('priority-table');t.replaceChildren();sorted(alerts).slice(0,6).forEach(a=>{const r=make('tr');cell(r,severity(a.gravite));cell(r,cap(a.conclusion));cell(r,a.ip,'mono');cell(r,a.id.toUpperCase(),'mono');cell(r,investigate(a.ip));t.append(r);});if(!alerts.length)emptyRow(t,hasData?'No alerts detected.':'No exported data.',5);}
    $('event-search').addEventListener('input',renderEvents);

    // NOUVEAU : representer l'arbre de preuve, sans recalculer les deductions.
    function proofNode(p) {
        if(p.type==='fait') {const row=make('div',undefined,'proof-row');const check=make('div',undefined,'proof-icon');check.append(icon('check'));row.append(check,make('span',cap(p.texte)));return row;}
        const node=make('div',undefined,'reasoning-block mt-2');
        const title=make('div',undefined,'d-flex align-items-center justify-content-between gap-2 mb-3');
        title.append(make('strong',p.id.toUpperCase(),'mono'),severity(p.gravite));node.append(title);
        (p.enfants||[]).forEach(child=>node.append(proofNode(child)));
        node.append(make('div',undefined,'logic-connector'));
        const result=make('div',undefined,'logic-result');result.append(make('div',cap(p.conclusion)),make('small',`${(p.enfants||[]).length} conditions satisfied (AND)`,'d-block mt-1'));node.append(result);
        return node;
    }
    function createReasoning(a) {
        const box=make('div',undefined,'mt-3');box.append(make('div','Logical proof','reasoning-heading'));
        if(a.preuve?.type==='regle')box.append(proofNode(a.preuve));
        else box.append(make('p','Proof tree unavailable. Regenerate the Prolog export.','muted'));
        box.append(make('p','Conclusion inferred by Prolog.','muted mt-3 mb-0'));return box;
    }
    function card(a,explain=false) {const n=make('article',undefined,'alert-card '+a.gravite);const h=make('div',undefined,'alert-card-header');h.append(severity(a.gravite),make('span',a.id.toUpperCase(),'rule-label'));
        n.append(h,make('h3',cap(a.conclusion)),make('p','IP address: '+a.ip,'muted mono mb-0'));if(explain)n.append(createReasoning(a));
        const f=make('div',undefined,'alert-card-footer');f.append(investigate(a.ip));if(!explain)f.append(button('View explanation','table-action',()=>openExplanation(a.key)));n.append(f);return n;}
    function renderAlerts() {const n=$('alerts-list');n.replaceChildren();const g=$('severity-filter').value;const q=$('alert-search').value.trim().toLowerCase();
        const rows=sorted(alerts.filter(a=>(g==='all'||a.gravite===g)&&[a.id,a.ip,a.conclusion,a.gravite].join(' ').toLowerCase().includes(q)));
        $('alert-count').textContent=`${rows.length} / ${alerts.length} alerts`;rows.forEach(a=>n.append(card(a)));if(!rows.length)empty(n,'No matching alerts.','shield');}
    function openAlerts(level='all') {$('severity-filter').value=level;$('alert-search').value='';renderAlerts();navigate('alerts');}
    $('severity-filter').addEventListener('change',renderAlerts);$('alert-search').addEventListener('input',renderAlerts);
    $('all-alerts').addEventListener('click',()=>openAlerts('all'));$('view-critical').addEventListener('click',()=>openAlerts('critical'));
    function option(text,value) {const n=make('option',text);n.value=value;return n;}
    function fillExplanations() {const s=$('explanation-select');s.replaceChildren(option('All detected alerts','all'));sorted(alerts).forEach(a=>s.append(option(a.id.toUpperCase()+' — '+a.ip,a.key)));}
    function renderExplanations() {const n=$('explanations-list');n.replaceChildren();const k=$('explanation-select').value;const rows=sorted(alerts.filter(a=>k==='all'||a.key===k));rows.forEach(a=>n.append(card(a,true)));if(!rows.length)empty(n,'No detected alerts to explain.','brain');}
    function openExplanation(k) {$('explanation-select').value=k;renderExplanations();navigate('explainable');}
    $('explanation-select').addEventListener('change',renderExplanations);

    // Investigation par IP : historique et preuves exportees.
    function fillIPs() {const s=$('ip-select');s.replaceChildren(option('Select an IP address',''));analyses.forEach(a=>s.append(option(a.ip,a.ip)));}
    function renderInvestigation(ip) {const n=$('investigation-result');n.replaceChildren();if(!ip){empty(n,'Select an IP address to begin.');return;}
        const a=analyses.find(x=>x.ip===ip);if(!a){empty(n,'IP address not found.');return;}
        const summary=make('article',undefined,'panel investigation-summary');const head=make('div',undefined,'ip-heading');const symbol=make('div',undefined,'ip-icon');symbol.append(icon('network'));
        const detail=make('div');detail.append(make('h2',ip,'mono'),status(a.etat));head.append(symbol,detail);summary.append(head,make('span',`${a.nombre_alertes} detected alerts`,'soft-label'));n.append(summary);
        const panel=make('article',undefined,'panel mb-4');panel.append(make('h2','Event timeline','mb-4'));const history=events.filter(e=>e.ip===ip).sort((x,y)=>String(x.heure).localeCompare(String(y.heure)));
        if(history.length){const timeline=make('div',undefined,'timeline');history.forEach(e=>{const item=make('div',undefined,'timeline-item');item.append(make('div',e.heure,'timeline-time'),make('p',cap(e.description),'timeline-text'));timeline.append(item);});panel.append(timeline);}else empty(panel,'No recorded observations.','activity');n.append(panel);
        n.append(make('h2','Associated alerts','section-title'));const list=make('div',undefined,'explanation-grid');const rows=sorted(alerts.filter(a=>a.ip===ip));rows.forEach(a=>list.append(card(a,true)));if(!rows.length)empty(list,'No alert detected by the logical rules.','shield');n.append(list);}
    function openInvestigation(ip) {$('ip-select').value=ip;renderInvestigation(ip);navigate('investigation');}
    $('ip-select').addEventListener('change',e=>renderInvestigation(e.target.value));

    // Graphique horaire, calcule exclusivement a partir du journal.
    function activityChart() {const dest=$('activity-view');dest.replaceChildren();const bins=new Map();let unknown=0;
        events.forEach(e=>{const t=String(e.heure);if(/^([01]\d|2[0-3]):[0-5]\d$/.test(t)){const h=Number(t.slice(0,2));bins.set(h,(bins.get(h)||0)+1);}else unknown++;});
        const keys=[...bins.keys()].sort((a,b)=>a-b);$('activity-range').textContent=unknown?`${unknown} without timestamp`:'Hourly counts';
        if(!keys.length){empty(dest,events.length?'No timestamped events.':'No events available.','activity');return;}
        const hours=Array.from({length:keys.at(-1)-keys[0]+1},(_,i)=>keys[0]+i);const counts=hours.map(h=>bins.get(h)||0);const max=Math.max(1,...counts),step=Math.max(1,Math.ceil(max/4)),top=step*Math.ceil(max/step);
        const chart=svg('svg',{viewBox:'0 0 620 260',role:'img','aria-label':'Event counts by hour'});
        const defs=svg('defs'),g=svg('linearGradient',{id:'activity-gradient',x1:'0%',y1:'0%',x2:'0%',y2:'100%'});g.append(svg('stop',{offset:'0%','stop-color':'#67e8f9'}),svg('stop',{offset:'100%','stop-color':'#2563eb','stop-opacity':'.65'}));defs.append(g);chart.append(defs);
        const left=42,right=605,base=218,height=185,slot=(right-left)/hours.length;
        for(let v=0;v<=top;v+=step){const y=base-v/top*height;chart.append(svg('line',{x1:left,x2:right,y1:y,y2:y,stroke:'#293950','stroke-dasharray':'4 5'}),svg('text',{x:30,y:y+4,'text-anchor':'end','font-size':11,fill:'#94a3b8'},v));}
        hours.forEach((h,i)=>{const v=counts[i],cx=left+(i+.5)*slot,w=Math.min(65,slot*.5),bh=v/top*height,t=String(h).padStart(2,'0')+':00';
            const bar=svg('rect',{x:cx-w/2,y:base-bh,width:w,height:bh,rx:5,fill:'url(#activity-gradient)',class:'chart-bar',tabindex:0,'aria-label':`${t}: ${v} events`});bar.append(svg('title',{},`${t} — ${v} events`));chart.append(bar);
            if(hours.length<=12||i%2===0)chart.append(svg('text',{x:cx,y:243,'text-anchor':'middle','font-size':11,fill:'#94a3b8'},t));if(v&&hours.length<=12)chart.append(svg('text',{x:cx,y:base-bh-9,'text-anchor':'middle','font-size':12,fill:'#e2e8f0'},v));});dest.append(chart);}
    function severityChart() {const dest=$('severity-view');dest.replaceChildren();if(!alerts.length){empty(dest,hasData?'No alerts detected.':'No exported data.','shield');return;}
        const layout=make('div',undefined,'donut-layout'),donut=make('div',undefined,'donut-chart'),legend=make('div',undefined,'chart-legend');let offset=0;const segments=[],desc=[];
        levels.forEach(g=>{const n=alerts.filter(a=>a.gravite===g).length,p=n/alerts.length*100;if(n){segments.push(`${colors[g]} ${offset}% ${offset+p}%`);offset+=p;}desc.push(`${cap(g)}: ${n}`);
            const row=button(undefined,'legend-row',()=>openAlerts(g)),dot=make('span',undefined,'legend-dot');dot.style.background=colors[g];row.append(dot,make('span',cap(g)),make('strong',n,'legend-value'));legend.append(row);});if(offset<100)segments.push(`#334155 ${offset}% 100%`);
        donut.style.background=`conic-gradient(${segments.join(', ')})`;donut.setAttribute('role','img');donut.setAttribute('aria-label',desc.join(', '));const hole=make('div',undefined,'donut-hole');hole.append(make('strong',alerts.length),make('span','Total alerts'));donut.append(hole);layout.append(donut,legend);dest.append(layout);}

    stats();renderIPs();renderEvents();renderPriority();renderAlerts();fillExplanations();renderExplanations();fillIPs();renderInvestigation('');activityChart();severityChart();navigate('dashboard');
})();
