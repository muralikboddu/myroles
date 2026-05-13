import { useState, useEffect, useCallback } from "react";

const API = "http://localhost:3001/api";

const TRACKS      = ["Geography","Industry","Product","Both"];
const SCOPES      = ["Global","Regional","Country","Local"];
const SCOPE_TYPES = ["Global","Regional","Country","Industry+Global","Industry+Region","Industry+Country"];
const GROUP_TYPES = ["Root","Region","Country","Industry","Product"];

const trackColor = (track, interim) => {
  if (interim) return { bg: "#FCEBEB", color: "#791F1F", label: "interim" };
  if (track === "Geography") return { bg: "#E6F1FB", color: "#0C447C", label: "geography" };
  if (track === "Industry")  return { bg: "#E1F5EE", color: "#085041", label: "industry" };
  if (track === "Product")   return { bg: "#EEEDFE", color: "#3C3489", label: "product" };
  if (track === "Both")      return { bg: "#FAEEDA", color: "#633806", label: "both tracks" };
  return { bg: "#F1EFE8", color: "#444441", label: track };
};

const Badge = ({ track, interim, future }) => {
  if (future) return <span style={{display:"inline-block",fontSize:11,padding:"2px 8px",borderRadius:6,background:"#FAEEDA",color:"#633806",marginRight:4}}>future role</span>;
  const c = trackColor(track, interim);
  return <span style={{display:"inline-block",fontSize:11,padding:"2px 8px",borderRadius:6,background:c.bg,color:c.color,marginRight:4}}>{c.label}</span>;
};

const Avatar = ({ initials, track }) => {
  const c = trackColor(track);
  return (
    <div style={{width:36,height:36,borderRadius:"50%",background:c.bg,color:c.color,display:"flex",alignItems:"center",justifyContent:"center",fontSize:12,fontWeight:500,flexShrink:0}}>
      {initials}
    </div>
  );
};

const Card = ({ children, style }) => (
  <div style={{background:"var(--color-background-primary)",border:"0.5px solid var(--color-border-tertiary)",borderRadius:"var(--border-radius-lg)",padding:"1rem 1.25rem",marginBottom:"1rem",...style}}>
    {children}
  </div>
);

const FL = ({ children }) => (
  <div style={{fontSize:11,color:"var(--color-text-tertiary)",textTransform:"uppercase",letterSpacing:"0.05em",marginBottom:4}}>{children}</div>
);

const Inp = ({ label, ...p }) => (
  <div style={{marginBottom:12}}>
    {label && <FL>{label}</FL>}
    <input style={{width:"100%",...p.style}} {...p}/>
  </div>
);

const Sel = ({ label, children, ...p }) => (
  <div style={{marginBottom:12}}>
    {label && <FL>{label}</FL>}
    <select style={{width:"100%",...p.style}} {...p}>{children}</select>
  </div>
);

const Toast = ({ msg, ok }) => msg ? (
  <div style={{padding:"10px 14px",borderRadius:"var(--border-radius-md)",marginBottom:12,fontSize:13,
    background:ok?"var(--color-background-success)":"var(--color-background-danger)",
    color:ok?"var(--color-text-success)":"var(--color-text-danger)",
    border:`0.5px solid ${ok?"var(--color-border-success)":"var(--color-border-danger)"}`}}>
    {msg}
  </div>
) : null;

const Sep = () => <hr style={{border:"none",borderTop:"0.5px solid var(--color-border-tertiary)",margin:"1rem 0"}}/>;

function useData(url) {
  const [data, setData] = useState([]);
  const load = useCallback(() => {
    if (url) fetch(url).then(r=>r.json()).then(setData).catch(()=>{});
  }, [url]);
  useEffect(() => { load(); }, [load]);
  return [data, load];
}

function PeopleLookup() {
  const [people] = useData(`${API}/persons`);
  const [sel, setSel] = useState("");
  const [detail, setDetail] = useState(null);

  const load = async id => {
    setSel(id);
    if (!id) { setDetail(null); return; }
    setDetail(await fetch(`${API}/persons/${id}`).then(r=>r.json()));
  };

  return (
    <div>
      <select value={sel} onChange={e=>load(e.target.value)} style={{width:"100%",marginBottom:"1rem"}}>
        <option value="">Select a person...</option>
        {people.map(p=><option key={p.id} value={p.id}>{p.name}</option>)}
      </select>
      {detail && (
        <Card>
          <div style={{display:"flex",alignItems:"center",gap:12,marginBottom:12}}>
            <Avatar initials={detail.initials} track={detail.memberships?.[0]?.track||"Both"}/>
            <div>
              <div style={{fontWeight:500,fontSize:15,color:"var(--color-text-primary)"}}>{detail.name}</div>
              <div style={{fontSize:12,color:"var(--color-text-secondary)"}}>{detail.email}</div>
              <div style={{marginTop:4}}>{detail.memberships?.map((m,i)=><Badge key={i} track={m.track} interim={m.is_interim} future={m.is_future}/>)}</div>
            </div>
          </div>
          <Sep/>
          {detail.memberships?.map((m,i)=>(
            <div key={i} style={{marginTop:i>0?12:0}}>
              <FL>Membership {i+1}</FL>
              <div style={{display:"grid",gridTemplateColumns:"1fr 1fr",gap:8,marginTop:6}}>
                <div><FL>Group</FL><div style={{fontSize:13,color:"var(--color-text-primary)"}}>{m.group_name}</div></div>
                <div><FL>Role</FL><div style={{fontSize:13,color:"var(--color-text-primary)"}}>{m.role_name}{m.is_interim?" (Interim)":""}</div></div>
                <div><FL>Scope type</FL><div style={{fontSize:13,color:"var(--color-text-primary)"}}>{m.scope_type||m.track}</div></div>
                <div><FL>Track</FL><Badge track={m.track} interim={m.is_interim} future={m.is_future}/></div>
              </div>
              {m.coverage_regions    && <div style={{marginTop:6}}><FL>Regions</FL><div style={{fontSize:12,color:"var(--color-text-secondary)"}}>{m.coverage_regions}</div></div>}
              {m.coverage_countries  && <div style={{marginTop:6}}><FL>Countries</FL><div style={{fontSize:12,color:"var(--color-text-secondary)"}}>{m.coverage_countries}</div></div>}
              {m.coverage_industries && <div style={{marginTop:6}}><FL>Industries</FL><div style={{fontSize:12,color:"var(--color-text-secondary)"}}>{m.coverage_industries}</div></div>}
              {i<detail.memberships.length-1 && <Sep/>}
            </div>
          ))}
        </Card>
      )}
    </div>
  );
}

function RollupExplorer() {
  const [people] = useData(`${API}/persons`);
  const [sel, setSel] = useState("");
  const [chains, setChains] = useState([]);

  const load = async id => {
    setSel(id);
    if (!id) { setChains([]); return; }
    setChains(await fetch(`${API}/rollup/${id}`).then(r=>r.json()));
  };

  const ts = t => {
    if (t==="Geography") return {background:"#E6F1FB",border:"0.5px solid #B5D4F4",color:"#0C447C"};
    if (t==="Industry")  return {background:"#E1F5EE",border:"0.5px solid #9FE1CB",color:"#085041"};
    if (t==="Product")   return {background:"#EEEDFE",border:"0.5px solid #CECBF6",color:"#3C3489"};
    return {background:"#FAEEDA",border:"0.5px solid #FAC775",color:"#633806"};
  };

  return (
    <div>
      <select value={sel} onChange={e=>load(e.target.value)} style={{width:"100%",marginBottom:"1rem"}}>
        <option value="">Select a person to unwind...</option>
        {people.map(p=><option key={p.id} value={p.id}>{p.name}</option>)}
      </select>
      {chains.map((c,ci)=>(
        <div key={ci} style={{marginBottom:"1rem"}}>
          <div style={{...ts(c.track),borderRadius:8,padding:"8px 12px",marginBottom:10,fontSize:12,fontWeight:500}}>
            {c.track} track roll-up{c.isInterim?" (interim)":""}
          </div>
          {c.chain.map((item,i)=>(
            <div key={i} style={{display:"flex",alignItems:"flex-start",gap:12}}>
              <div style={{display:"flex",flexDirection:"column",alignItems:"center"}}>
                <div style={{width:10,height:10,borderRadius:"50%",background:item.group_name==="GLOBAL"?"#3C3489":"#378ADD",marginTop:4,flexShrink:0}}/>
                {i<c.chain.length-1 && <div style={{width:2,flex:1,background:"var(--color-border-secondary)",minHeight:24}}/>}
              </div>
              <div style={{background:"var(--color-background-secondary)",border:"0.5px solid var(--color-border-tertiary)",borderRadius:8,padding:"8px 12px",flex:1,marginBottom:i<c.chain.length-1?10:0}}>
                <div style={{fontSize:14,fontWeight:500,color:"var(--color-text-primary)"}}>{item.person_name}</div>
                <div style={{fontSize:12,color:"var(--color-text-secondary)"}}>{item.role_name}</div>
                <div style={{fontSize:11,color:"var(--color-text-tertiary)",marginTop:2}}>{item.group_name} · {item.scope_type}</div>
              </div>
            </div>
          ))}
        </div>
      ))}
    </div>
  );
}

function GroupsTab() {
  const [groups] = useData(`${API}/groups`);
  const [filter, setFilter] = useState("all");
  const types = ["all","Region","Country","Industry","Product"];
  const filtered = filter==="all" ? groups : groups.filter(g=>g.type===filter);
  return (
    <div>
      <div style={{display:"flex",gap:8,marginBottom:"1rem",flexWrap:"wrap"}}>
        {types.map(t=>(
          <button key={t} onClick={()=>setFilter(t)}
            style={{padding:"5px 12px",borderRadius:8,border:"0.5px solid var(--color-border-secondary)",fontSize:12,cursor:"pointer",
              background:filter===t?"#E6F1FB":"var(--color-background-primary)",
              color:filter===t?"#0C447C":"var(--color-text-secondary)"}}>
            {t}
          </button>
        ))}
      </div>
      <div style={{display:"flex",flexWrap:"wrap",gap:8}}>
        {filtered.filter(g=>g.type!=="Root").map(g=>(
          <div key={g.id} style={{background:"var(--color-background-secondary)",border:"0.5px solid var(--color-border-tertiary)",borderRadius:8,padding:"8px 10px",minWidth:140}}>
            <div style={{fontSize:12,fontWeight:500,color:"var(--color-text-primary)"}}>{g.name}</div>
            <div style={{fontSize:11,color:"var(--color-text-tertiary)"}}>{g.type}</div>
            {g.parent_group_name && <div style={{fontSize:11,color:"var(--color-text-secondary)",marginTop:2}}>↑ {g.parent_group_name}</div>}
          </div>
        ))}
      </div>
    </div>
  );
}

function QueryTab() {
  const [result, setResult] = useState(null);
  const [title, setTitle]   = useState("");
  const queries = [
    {label:"Who covers India?",      fn:()=>fetch(`${API}/query/country/grp-024`).then(r=>r.json()),       title:"Coverage: India"},
    {label:"Healthcare team?",       fn:()=>fetch(`${API}/query/industry/grp-032`).then(r=>r.json()),      title:"Industry: Healthcare"},
    {label:"Americas team?",         fn:()=>fetch(`${API}/query/region/grp-002`).then(r=>r.json()),        title:"Region: Americas"},
    {label:"TMT team?",              fn:()=>fetch(`${API}/query/industry/grp-035`).then(r=>r.json()),      title:"Industry: TMT"},
    {label:"Who has dual roles?",    fn:()=>fetch(`${API}/query/dual-roles`).then(r=>r.json()),            title:"Dual role holders"},
    {label:"Reports to Alison?",     fn:()=>fetch(`${API}/memberships?groupId=grp-001`).then(r=>r.json()),title:"Direct reports to Alison"},
    {label:"Future scope roles?",    fn:()=>fetch(`${API}/memberships?scopeType=Industry%2BCountry`).then(r=>r.json()),title:"Scope: Industry+Country"},
  ];
  const run = async q => { setTitle(q.title); setResult(await q.fn()); };
  return (
    <div>
      <div style={{display:"flex",flexWrap:"wrap",gap:8,marginBottom:"1rem"}}>
        {queries.map((q,i)=>(
          <button key={i} onClick={()=>run(q)}
            style={{padding:"6px 12px",borderRadius:8,border:"0.5px solid var(--color-border-secondary)",fontSize:12,cursor:"pointer",background:"var(--color-background-primary)",color:"var(--color-text-secondary)"}}>
            {q.label}
          </button>
        ))}
      </div>
      {result && (
        <Card>
          <FL>{title} — {result.length} result{result.length!==1?"s":""}</FL>
          {result.map((r,i)=>(
            <div key={i} style={{display:"flex",alignItems:"center",gap:10,padding:"8px 0",borderBottom:i<result.length-1?"0.5px solid var(--color-border-tertiary)":"none"}}>
              <Avatar initials={r.initials||r.name?.slice(0,2).toUpperCase()||"??"} track={r.track||"Both"}/>
              <div style={{flex:1}}>
                <div style={{fontSize:13,fontWeight:500,color:"var(--color-text-primary)"}}>{r.person_name||r.name}</div>
                <div style={{fontSize:11,color:"var(--color-text-secondary)"}}>{r.role_name||""} {r.group_name?`· ${r.group_name}`:""}</div>
              </div>
              {r.track && <Badge track={r.track} interim={r.is_interim} future={r.is_future}/>}
              {r.membership_count && <span style={{fontSize:11,color:"var(--color-text-tertiary)"}}>{r.membership_count} roles</span>}
            </div>
          ))}
        </Card>
      )}
    </div>
  );
}

function CreateRole({ onDone }) {
  const [f, setF] = useState({id:"",name:"",scope:"Global",track:"Both",scope_type:"Global",is_interim:false,description:""});
  const [toast, setToast] = useState(null);
  const s = (k,v) => setF(p=>({...p,[k]:v}));

  const submit = async () => {
    if (!f.id||!f.name) { setToast({msg:"ID and name required",ok:false}); return; }
    try {
      const res = await fetch(`${API}/roles`,{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({...f,is_interim:f.is_interim?1:0})});
      if (!res.ok) throw new Error((await res.json()).error);
      setToast({msg:`Role "${f.name}" created`,ok:true});
      setF({id:"",name:"",scope:"Global",track:"Both",scope_type:"Global",is_interim:false,description:""});
      onDone?.();
    } catch(e) { setToast({msg:e.message,ok:false}); }
  };

  return (
    <Card>
      <div style={{fontSize:14,fontWeight:500,color:"var(--color-text-primary)",marginBottom:12}}>
        <i className="ti ti-shield-check" aria-hidden style={{marginRight:6}}/>New role — Role Service
      </div>
      <Toast msg={toast?.msg} ok={toast?.ok}/>
      <div style={{display:"grid",gridTemplateColumns:"1fr 1fr",gap:"0 12px"}}>
        <Inp label="Role ID" placeholder="e.g. role-009" value={f.id} onChange={e=>s("id",e.target.value)}/>
        <Inp label="Role name" placeholder="e.g. Deputy Head" value={f.name} onChange={e=>s("name",e.target.value)}/>
      </div>
      <div style={{display:"grid",gridTemplateColumns:"1fr 1fr 1fr",gap:"0 12px"}}>
        <Sel label="Scope" value={f.scope} onChange={e=>s("scope",e.target.value)}>{SCOPES.map(x=><option key={x}>{x}</option>)}</Sel>
        <Sel label="Track" value={f.track} onChange={e=>s("track",e.target.value)}>{TRACKS.map(x=><option key={x}>{x}</option>)}</Sel>
        <Sel label="Scope type" value={f.scope_type} onChange={e=>s("scope_type",e.target.value)}>{SCOPE_TYPES.map(x=><option key={x}>{x}</option>)}</Sel>
      </div>
      <label style={{display:"flex",alignItems:"center",gap:6,fontSize:13,color:"var(--color-text-secondary)",marginBottom:12}}>
        <input type="checkbox" checked={f.is_interim} onChange={e=>s("is_interim",e.target.checked)}/>Mark as interim
      </label>
      <Inp label="Description (optional)" placeholder="What does this role cover?" value={f.description} onChange={e=>s("description",e.target.value)}/>
      <button onClick={submit}><i className="ti ti-plus" aria-hidden style={{marginRight:6}}/>Create role</button>
    </Card>
  );
}

function CreateGroup({ onDone }) {
  const [groups] = useData(`${API}/groups`);
  const [labels] = useData(`${API}/labels`);
  const [f, setF] = useState({id:"",name:"",type:"Region",track:"Geography",label_id:"lbl-geo",parent_group_id:""});
  const [toast, setToast] = useState(null);
  const s = (k,v) => setF(p=>({...p,[k]:v}));

  const submit = async () => {
    if (!f.id||!f.name) { setToast({msg:"ID and name required",ok:false}); return; }
    try {
      const res = await fetch(`${API}/groups`,{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({...f,parent_group_id:f.parent_group_id||null})});
      if (!res.ok) throw new Error((await res.json()).error);
      setToast({msg:`Group "${f.name}" created`,ok:true});
      setF({id:"",name:"",type:"Region",track:"Geography",label_id:"lbl-geo",parent_group_id:""});
      onDone?.();
    } catch(e) { setToast({msg:e.message,ok:false}); }
  };

  return (
    <Card>
      <div style={{fontSize:14,fontWeight:500,color:"var(--color-text-primary)",marginBottom:12}}>
        <i className="ti ti-folder-plus" aria-hidden style={{marginRight:6}}/>New group — Teams Service
      </div>
      <Toast msg={toast?.msg} ok={toast?.ok}/>
      <div style={{display:"grid",gridTemplateColumns:"1fr 1fr",gap:"0 12px"}}>
        <Inp label="Group ID" placeholder="e.g. grp-050" value={f.id} onChange={e=>s("id",e.target.value)}/>
        <Inp label="Group name" placeholder="e.g. Middle East" value={f.name} onChange={e=>s("name",e.target.value)}/>
      </div>
      <div style={{display:"grid",gridTemplateColumns:"1fr 1fr 1fr",gap:"0 12px"}}>
        <Sel label="Type" value={f.type} onChange={e=>s("type",e.target.value)}>{GROUP_TYPES.map(x=><option key={x}>{x}</option>)}</Sel>
        <Sel label="Track" value={f.track} onChange={e=>s("track",e.target.value)}>{TRACKS.map(x=><option key={x}>{x}</option>)}</Sel>
        <Sel label="Label" value={f.label_id} onChange={e=>s("label_id",e.target.value)}>{labels.map(l=><option key={l.id} value={l.id}>{l.name}</option>)}</Sel>
      </div>
      <Sel label="Parent group (optional)" value={f.parent_group_id} onChange={e=>s("parent_group_id",e.target.value)}>
        <option value="">— no parent —</option>
        {groups.map(g=><option key={g.id} value={g.id}>{g.name} ({g.type})</option>)}
      </Sel>
      <button onClick={submit}><i className="ti ti-plus" aria-hidden style={{marginRight:6}}/>Create group</button>
    </Card>
  );
}

function CreatePerson({ onDone }) {
  const [f, setF] = useState({id:"",name:"",email:"",initials:""});
  const [toast, setToast] = useState(null);
  const s = (k,v) => setF(p=>({...p,[k]:v}));

  const autoInit = name => {
    const parts = name.trim().split(/\s+/);
    return parts.length>=2 ? (parts[0][0]+parts[parts.length-1][0]).toUpperCase() : name.slice(0,2).toUpperCase();
  };

  const submit = async () => {
    if (!f.id||!f.name) { setToast({msg:"ID and name required",ok:false}); return; }
    try {
      const res = await fetch(`${API}/persons`,{method:"POST",headers:{"Content-Type":"application/json"},
        body:JSON.stringify({...f,initials:f.initials||autoInit(f.name),email:f.email||null})});
      if (!res.ok) throw new Error((await res.json()).error);
      setToast({msg:`Person "${f.name}" created`,ok:true});
      setF({id:"",name:"",email:"",initials:""});
      onDone?.();
    } catch(e) { setToast({msg:e.message,ok:false}); }
  };

  return (
    <Card>
      <div style={{fontSize:14,fontWeight:500,color:"var(--color-text-primary)",marginBottom:12}}>
        <i className="ti ti-user-plus" aria-hidden style={{marginRight:6}}/>New person — Teams Service
      </div>
      <Toast msg={toast?.msg} ok={toast?.ok}/>
      <div style={{display:"grid",gridTemplateColumns:"1fr 1fr",gap:"0 12px"}}>
        <Inp label="Person ID" placeholder="e.g. p022" value={f.id} onChange={e=>s("id",e.target.value)}/>
        <Inp label="Full name" placeholder="e.g. Jane Smith" value={f.name}
          onChange={e=>{ s("name",e.target.value); if(!f.initials) s("initials",autoInit(e.target.value)); }}/>
      </div>
      <div style={{display:"grid",gridTemplateColumns:"1fr 1fr",gap:"0 12px"}}>
        <Inp label="Email (optional)" placeholder="jane.smith@db.com" value={f.email} onChange={e=>s("email",e.target.value)}/>
        <Inp label="Initials (auto-filled)" placeholder="JS" value={f.initials} onChange={e=>s("initials",e.target.value)}/>
      </div>
      <button onClick={submit}><i className="ti ti-plus" aria-hidden style={{marginRight:6}}/>Create person</button>
    </Card>
  );
}

function CreateMembership({ onDone }) {
  const [people]  = useData(`${API}/persons`);
  const [groups]  = useData(`${API}/groups`);
  const [roles]   = useData(`${API}/roles`);
  const [f, setF] = useState({id:"",person_id:"",group_id:"",role_id:"",track:"Geography",scope_type:"Regional",
                               is_primary:true,is_interim:false,is_future:false,
                               cov_regions:[],cov_countries:[],cov_industries:[]});
  const [toast, setToast] = useState(null);
  const s = (k,v) => setF(p=>({...p,[k]:v}));

  const regions    = groups.filter(g=>g.type==="Region");
  const countries  = groups.filter(g=>g.type==="Country");
  const industries = groups.filter(g=>g.type==="Industry");

  const tog = (arr,id) => arr.includes(id) ? arr.filter(x=>x!==id) : [...arr,id];

  const chip = active => ({
    display:"inline-block",padding:"3px 10px",borderRadius:20,fontSize:11,cursor:"pointer",marginRight:4,marginBottom:4,
    background:active?"#E6F1FB":"var(--color-background-secondary)",
    color:active?"#0C447C":"var(--color-text-secondary)",
    border:active?"0.5px solid #B5D4F4":"0.5px solid var(--color-border-tertiary)"
  });

  const submit = async () => {
    if (!f.id||!f.person_id||!f.group_id||!f.role_id)
      { setToast({msg:"ID, person, group and role are all required",ok:false}); return; }
    try {
      const payload = {id:f.id,person_id:f.person_id,group_id:f.group_id,role_id:f.role_id,
        track:f.track,scope_type:f.scope_type,
        is_primary:f.is_primary?1:0,is_interim:f.is_interim?1:0,is_future:f.is_future?1:0,
        coverage_regions:   f.cov_regions.length    ? f.cov_regions    : null,
        coverage_countries: f.cov_countries.length  ? f.cov_countries  : null,
        coverage_industries:f.cov_industries.length ? f.cov_industries : null,
      };
      const res = await fetch(`${API}/memberships`,{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify(payload)});
      if (!res.ok) throw new Error((await res.json()).error);
      setToast({msg:"Membership created successfully",ok:true});
      setF({id:"",person_id:"",group_id:"",role_id:"",track:"Geography",scope_type:"Regional",
            is_primary:true,is_interim:false,is_future:false,cov_regions:[],cov_countries:[],cov_industries:[]});
      onDone?.();
    } catch(e) { setToast({msg:e.message,ok:false}); }
  };

  return (
    <Card>
      <div style={{fontSize:14,fontWeight:500,color:"var(--color-text-primary)",marginBottom:12}}>
        <i className="ti ti-link" aria-hidden style={{marginRight:6}}/>New membership — Teams Service
      </div>
      <Toast msg={toast?.msg} ok={toast?.ok}/>
      <div style={{display:"grid",gridTemplateColumns:"1fr 1fr",gap:"0 12px"}}>
        <Inp label="Membership ID" placeholder="e.g. mem-023" value={f.id} onChange={e=>s("id",e.target.value)}/>
        <Sel label="Person" value={f.person_id} onChange={e=>s("person_id",e.target.value)}>
          <option value="">Select person...</option>
          {people.map(p=><option key={p.id} value={p.id}>{p.name}</option>)}
        </Sel>
      </div>
      <div style={{display:"grid",gridTemplateColumns:"1fr 1fr",gap:"0 12px"}}>
        <Sel label="Group" value={f.group_id} onChange={e=>s("group_id",e.target.value)}>
          <option value="">Select group...</option>
          {groups.map(g=><option key={g.id} value={g.id}>{g.name} ({g.type})</option>)}
        </Sel>
        <Sel label="Role" value={f.role_id} onChange={e=>s("role_id",e.target.value)}>
          <option value="">Select role...</option>
          {roles.map(r=><option key={r.id} value={r.id}>{r.name}</option>)}
        </Sel>
      </div>
      <div style={{display:"grid",gridTemplateColumns:"1fr 1fr",gap:"0 12px"}}>
        <Sel label="Track" value={f.track} onChange={e=>s("track",e.target.value)}>{TRACKS.map(x=><option key={x}>{x}</option>)}</Sel>
        <Sel label="Scope type" value={f.scope_type} onChange={e=>s("scope_type",e.target.value)}>{SCOPE_TYPES.map(x=><option key={x}>{x}</option>)}</Sel>
      </div>
      <div style={{display:"flex",gap:16,marginBottom:12,flexWrap:"wrap"}}>
        {[["is_primary","Primary"],["is_interim","Interim"],["is_future","Future / planned"]].map(([k,lbl])=>(
          <label key={k} style={{display:"flex",alignItems:"center",gap:6,fontSize:13,color:"var(--color-text-secondary)"}}>
            <input type="checkbox" checked={f[k]} onChange={e=>s(k,e.target.checked)}/>{lbl}
          </label>
        ))}
      </div>
      <Sep/>
      <FL>Coverage regions — click to select</FL>
      <div style={{marginTop:4,marginBottom:12}}>{regions.map(g=><span key={g.id} style={chip(f.cov_regions.includes(g.id))} onClick={()=>s("cov_regions",tog(f.cov_regions,g.id))}>{g.name}</span>)}</div>
      <FL>Coverage countries — click to select</FL>
      <div style={{marginTop:4,marginBottom:12}}>{countries.map(g=><span key={g.id} style={chip(f.cov_countries.includes(g.id))} onClick={()=>s("cov_countries",tog(f.cov_countries,g.id))}>{g.name}</span>)}</div>
      <FL>Coverage industries — click to select</FL>
      <div style={{marginTop:4,marginBottom:12}}>{industries.map(g=><span key={g.id} style={chip(f.cov_industries.includes(g.id))} onClick={()=>s("cov_industries",tog(f.cov_industries,g.id))}>{g.name}</span>)}</div>
      <button onClick={submit}><i className="ti ti-plus" aria-hidden style={{marginRight:6}}/>Create membership</button>
    </Card>
  );
}

export default function App() {
  const [tab, setTab] = useState("people");
  const [rk, setRk]  = useState(0);
  const refresh = () => setRk(k=>k+1);

  const tabs = [
    {id:"people",  label:"People",    icon:"ti-user",         group:"view"},
    {id:"rollup",  label:"Roll-up",   icon:"ti-sitemap",      group:"view"},
    {id:"groups",  label:"Groups",    icon:"ti-folder",       group:"view"},
    {id:"query",   label:"Queries",   icon:"ti-search",       group:"view"},
    {id:"c-role",  label:"+ Role",    icon:"ti-shield-check", group:"create"},
    {id:"c-group", label:"+ Group",   icon:"ti-folder-plus",  group:"create"},
    {id:"c-person",label:"+ Person",  icon:"ti-user-plus",    group:"create"},
    {id:"c-mem",   label:"+ Membership",icon:"ti-link",       group:"create"},
  ];

  return (
    <div style={{maxWidth:900,margin:"0 auto",padding:"2rem 1rem",fontFamily:"system-ui,sans-serif"}}>
      <div style={{marginBottom:"1.5rem"}}>
        <div style={{fontSize:20,fontWeight:500,color:"var(--color-text-primary)"}}>IBCM Role & Teams Service</div>
        <div style={{fontSize:13,color:"var(--color-text-tertiary)",marginTop:2}}>Deutsche Bank · Global Investment Banking & Capital Markets · Demo</div>
      </div>

      <div style={{display:"flex",gap:6,marginBottom:"1.5rem",flexWrap:"wrap",alignItems:"center"}}>
        <span style={{fontSize:11,color:"var(--color-text-tertiary)",marginRight:4}}>VIEW</span>
        {tabs.filter(t=>t.group==="view").map(t=>(
          <button key={t.id} onClick={()=>setTab(t.id)}
            style={{padding:"6px 12px",borderRadius:8,border:"0.5px solid var(--color-border-secondary)",fontSize:12,cursor:"pointer",
              background:tab===t.id?"#E6F1FB":"var(--color-background-primary)",
              color:tab===t.id?"#0C447C":"var(--color-text-secondary)",
              borderColor:tab===t.id?"#B5D4F4":"var(--color-border-secondary)"}}>
            <i className={`ti ${t.icon}`} aria-hidden style={{marginRight:5,fontSize:12}}/>{t.label}
          </button>
        ))}
        <span style={{fontSize:11,color:"var(--color-text-tertiary)",marginLeft:8,marginRight:4}}>CREATE</span>
        {tabs.filter(t=>t.group==="create").map(t=>(
          <button key={t.id} onClick={()=>setTab(t.id)}
            style={{padding:"6px 12px",borderRadius:8,border:"0.5px solid var(--color-border-secondary)",fontSize:12,cursor:"pointer",
              background:tab===t.id?"#E1F5EE":"var(--color-background-primary)",
              color:tab===t.id?"#085041":"var(--color-text-secondary)",
              borderColor:tab===t.id?"#9FE1CB":"var(--color-border-secondary)"}}>
            <i className={`ti ${t.icon}`} aria-hidden style={{marginRight:5,fontSize:12}}/>{t.label}
          </button>
        ))}
      </div>

      {tab==="people"   && <PeopleLookup key={rk}/>}
      {tab==="rollup"   && <RollupExplorer key={rk}/>}
      {tab==="groups"   && <GroupsTab key={rk}/>}
      {tab==="query"    && <QueryTab/>}
      {tab==="c-role"   && <CreateRole onDone={refresh}/>}
      {tab==="c-group"  && <CreateGroup onDone={refresh}/>}
      {tab==="c-person" && <CreatePerson onDone={refresh}/>}
      {tab==="c-mem"    && <CreateMembership onDone={refresh}/>}
    </div>
  );
}
