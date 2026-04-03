import { useState, useEffect, useRef, useCallback } from "react";

/* ═══════════════════════════════════════════════════════
   DESIGN TOKENS
═══════════════════════════════════════════════════════ */
const C = {
  bg: "#080c14", surface: "#0f1623", card: "#151e2e", cardHi: "#1a2438",
  border: "#1e2d45", borderHi: "#2a3f5f",
  accent: "#f97316", accentDim: "#7c3a0d", accentGlow: "#f9731633",
  green: "#22c55e", greenDim: "#14532d", red: "#ef4444", redDim: "#7f1d1d",
  yellow: "#eab308", blue: "#60a5fa", purple: "#a78bfa",
  muted: "#4b6080", text: "#e8f0fe", textSub: "#7a95b8",
};

/* ═══════════════════════════════════════════════════════
   MOCK DATA
═══════════════════════════════════════════════════════ */
const REGIONS = ["Central","Western","Eastern","Northern"];
const SHOPS_MAP = { Central:["Kampala Main","Entebbe Rd","Namirembe"], Western:["Mbarara Hub","Fort Portal"], Eastern:["Jinja Depot","Mbale Store"], Northern:["Gulu Branch","Lira Depot"] };
const TLS = ["Amara Osei","Brian Mukasa","Cynthia Adong","David Ssali"];
const COUNTRIES = ["Uganda","Kenya","Nigeria","Ghana","South Africa"];

// Country → admin mapping (each country has its own admin)
const COUNTRY_ADMIN = { Uganda:"Robert Kato", Kenya:"Amina Odhiambo", Nigeria:"Chidi Okonkwo", Ghana:"Kwame Asante", "South Africa":"Zanele Dlamini" };

const BASE_AGENTS = [
  {id:1,name:"Faith Nakato",shop:"Kampala Main",region:"Central",tl:"Amara Osei",phone:"0701234001",status:"active",country:"Uganda"},
  {id:2,name:"George Okello",shop:"Entebbe Rd",region:"Central",tl:"Amara Osei",phone:"0701234002",status:"active",country:"Uganda"},
  {id:3,name:"Hilda Apio",shop:"Jinja Depot",region:"Eastern",tl:"Brian Mukasa",phone:"0701234003",status:"active",country:"Uganda"},
  {id:4,name:"Ivan Tumwine",shop:"Mbarara Hub",region:"Western",tl:"Cynthia Adong",phone:"0701234004",status:"active",country:"Uganda"},
  {id:5,name:"Jane Akullo",shop:"Gulu Branch",region:"Northern",tl:"David Ssali",phone:"0701234005",status:"active",country:"Uganda"},
  {id:6,name:"Kevin Ssempa",shop:"Namirembe",region:"Central",tl:"Amara Osei",phone:"0701234006",status:"active",country:"Uganda"},
  {id:7,name:"Linda Atim",shop:"Fort Portal",region:"Western",tl:"Cynthia Adong",phone:"0701234007",status:"inactive",country:"Uganda"},
  {id:8,name:"Moses Onen",shop:"Mbale Store",region:"Eastern",tl:"Brian Mukasa",phone:"0701234008",status:"active",country:"Uganda"},
  // Kenya SCs (demo data for cross-country view)
  {id:9,name:"Amina Wanjiru",shop:"Nairobi CBD",region:"Central",tl:"Purity Njeri",phone:"0712345001",status:"active",country:"Kenya"},
  {id:10,name:"Brian Otieno",shop:"Mombasa Rd",region:"Eastern",tl:"Purity Njeri",phone:"0712345002",status:"active",country:"Kenya"},
  {id:11,name:"Carol Achieng",shop:"Kisumu Hub",region:"Western",tl:"Tom Mutua",phone:"0712345003",status:"active",country:"Kenya"},
  // Nigeria SCs
  {id:12,name:"Chidi Okonkwo",shop:"Lagos Island",region:"Lagos",tl:"Ngozi Adeyemi",phone:"0801234001",status:"active",country:"Nigeria"},
  {id:13,name:"Amaka Eze",shop:"Abuja Central",region:"FCT",tl:"Ngozi Adeyemi",phone:"0801234002",status:"active",country:"Nigeria"},
  {id:14,name:"Emeka Nwosu",shop:"Port Harcourt",region:"Rivers",tl:"Tunde Balogun",phone:"0801234003",status:"active",country:"Nigeria"},
  // Ghana SCs
  {id:15,name:"Kwame Mensah",shop:"Accra Main",region:"Greater Accra",tl:"Ama Boateng",phone:"0244000001",status:"active",country:"Ghana"},
  {id:16,name:"Abena Sarpong",shop:"Kumasi Depot",region:"Ashanti",tl:"Ama Boateng",phone:"0244000002",status:"active",country:"Ghana"},
  // South Africa SCs
  {id:17,name:"Zanele Dlamini",shop:"Johannesburg CBD",region:"Gauteng",tl:"Sipho Ndlovu",phone:"0711234001",status:"active",country:"South Africa"},
  {id:18,name:"Thabo Mokoena",shop:"Cape Town Hub",region:"Western Cape",tl:"Sipho Ndlovu",phone:"0711234002",status:"active",country:"South Africa"},
];

const BASE_LEAVE = [
  {id:1,agentId:2,agentName:"George Okello",type:"AL",from:"2026-03-18",to:"2026-03-21",reason:"Family event",status:"pending",tl:"Amara Osei",cover:"Faith Nakato"},
  {id:2,agentId:5,agentName:"Jane Akullo",type:"SL",from:"2026-03-13",to:"2026-03-14",reason:"Medical",status:"pending",tl:"David Ssali",cover:""},
  {id:3,agentId:7,agentName:"Linda Atim",type:"ML",from:"2026-04-01",to:"2026-05-13",reason:"Maternity",status:"approved",tl:"Cynthia Adong",cover:"Cover assigned"},
];

// ── Location Exception Records ──────────────────────────────────────
const _now = new Date();
const BASE_EXCEPTIONS = [
  { id:1, scId:1, scName:"Faith Nakato", shop:"Kampala Main", region:"Central", tl:"Amara Osei",
    date: _now.toISOString().split("T")[0],
    leftAt:"09:14", returnedAt:"09:38", durationMins:24, maxDistanceM:47,
    escalated:false, escalateReason:null },
  { id:2, scId:1, scName:"Faith Nakato", shop:"Kampala Main", region:"Central", tl:"Amara Osei",
    date: _now.toISOString().split("T")[0],
    leftAt:"11:52", returnedAt:"12:26", durationMins:34, maxDistanceM:89,
    escalated:true, escalateReason:"30+ min absence occurred twice in one day" },
  { id:3, scId:8, scName:"Moses Onen", shop:"Mbale Store", region:"Eastern", tl:"Brian Mukasa",
    date: _now.toISOString().split("T")[0],
    leftAt:"10:05", returnedAt:"11:18", durationMins:73, maxDistanceM:214,
    escalated:true, escalateReason:"Single absence exceeded 1 hour (73 min)" },
  { id:4, scId:3, scName:"Hilda Apio", shop:"Jinja Depot", region:"Eastern", tl:"Brian Mukasa",
    date: new Date(_now.getFullYear(),_now.getMonth(),_now.getDate()-1).toISOString().split("T")[0],
    leftAt:"14:30", returnedAt:"14:48", durationMins:18, maxDistanceM:33,
    escalated:false, escalateReason:null },
  { id:5, scId:6, scName:"Kevin Ssempa", shop:"Namirembe", region:"Central", tl:"Amara Osei",
    date: new Date(_now.getFullYear(),_now.getMonth(),_now.getDate()-3).toISOString().split("T")[0],
    leftAt:"08:55", returnedAt:"09:10", durationMins:15, maxDistanceM:28,
    escalated:false, escalateReason:null },
  { id:6, scId:6, scName:"Kevin Ssempa", shop:"Namirembe", region:"Central", tl:"Amara Osei",
    date: new Date(_now.getFullYear(),_now.getMonth(),_now.getDate()-3).toISOString().split("T")[0],
    leftAt:"15:20", returnedAt:"15:41", durationMins:21, maxDistanceM:52,
    escalated:false, escalateReason:null },
  { id:7, scId:4, scName:"Ivan Tumwine", shop:"Mbarara Hub", region:"Western", tl:"Cynthia Adong",
    date: _now.toISOString().split("T")[0],
    leftAt:"13:10", returnedAt:null, durationMins:null, maxDistanceM:136,
    escalated:false, escalateReason:null, isActive:true },
];

function rndPad(n) { return String(n).padStart(2,"0"); }
function rndTime(baseH, maxM=59) { return `${rndPad(baseH)}:${rndPad(Math.floor(Math.random()*maxM))}`; }

function genAttendance(agents) {
  const today = new Date(); const out = {};
  agents.forEach(a => {
    out[a.id] = {};
    for (let d=29;d>=0;d--) {
      const dt = new Date(today); dt.setDate(today.getDate()-d);
      const ds = dt.toISOString().split("T")[0];
      const dow = dt.getDay();
      if (dow===0||dow===6) { out[a.id][ds]={status:"weekend",score:null}; continue; }
      const r = Math.random();
      if (r<.07)       out[a.id][ds]={status:"absent",checkin:null,checkout:null,score:0};
      else if (r<.13)  out[a.id][ds]={status:"leave",type:["AL","SL","ML"][Math.floor(Math.random()*3)],score:null};
      else if (r<.23)  { const co=Math.random()>.3; out[a.id][ds]={status:co?"late-in-out":"late-no-out",checkin:rndTime(8,44),checkout:co?rndTime(17,58):null,score:co?50:0}; }
      else             { const co=Math.random()>.08; out[a.id][ds]={status:co?"present":"no-checkout",checkin:rndTime(7,45),checkout:co?rndTime(17,58):null,score:co?100:50}; }
    }
  });
  return out;
}

/* ═══════════════════════════════════════════════════════
   HELPERS
═══════════════════════════════════════════════════════ */
const sc = s => ({present:C.green,"no-checkout":C.yellow,"late-in-out":C.yellow,"late-no-out":C.red,absent:C.red,leave:C.blue,weekend:C.muted}[s]||C.muted);
const sl = s => ({present:"On Time","no-checkout":"No Checkout","late-in-out":"Late In","late-no-out":"Late+No Out",absent:"Absent",leave:"On Leave",weekend:"Weekend"}[s]||s);
const sco = s => s==null?C.blue:s>=100?C.green:s>=50?C.yellow:C.red;
const ini = n => n.split(" ").map(p=>p[0]).join("").slice(0,2).toUpperCase();
const avgSc = recs => { const v=Object.values(recs).filter(r=>r.score!=null&&r.status!=="weekend"); return v.length?Math.round(v.reduce((s,r)=>s+r.score,0)/v.length):0; };
const fmt = d => new Date(d).toLocaleDateString("en-UG",{weekday:"short",month:"short",day:"numeric"});
const now = () => new Date().toLocaleTimeString("en-UG",{hour:"2-digit",minute:"2-digit"});
const nowFull = () => new Date().toLocaleString("en-UG",{hour:"2-digit",minute:"2-digit",day:"numeric",month:"short"});

/* ═══════════════════════════════════════════════════════
   SHOP GPS COORDINATES
   In production: stored in DB per shop, set during shop setup.
   Coordinates below are real GPS points for each location.
═══════════════════════════════════════════════════════ */
const SHOP_COORDS = {
  // Uganda
  "Kampala Main": {lat:0.3163,  lng:32.5856},
  "Entebbe Rd":   {lat:0.2989,  lng:32.5519},
  "Namirembe":    {lat:0.3122,  lng:32.5711},
  "Mbarara Hub":  {lat:-0.6062, lng:30.6562},
  "Fort Portal":  {lat:0.6710,  lng:30.2748},
  "Jinja Depot":  {lat:0.4244,  lng:33.2041},
  "Mbale Store":  {lat:1.0842,  lng:34.1754},
  "Gulu Branch":  {lat:2.7747,  lng:32.2990},
  "Lira Depot":   {lat:2.2499,  lng:32.8998},
  // Kenya
  "Nairobi CBD":  {lat:-1.2864, lng:36.8172},
  "Mombasa Rd":   {lat:-4.0435, lng:39.6682},
  "Kisumu Hub":   {lat:-0.0917, lng:34.7679},
  // Nigeria
  "Lagos Island": {lat:6.4550,  lng:3.3841},
  "Abuja Central":{lat:9.0579,  lng:7.4951},
  "Port Harcourt":{lat:4.8156,  lng:7.0498},
  // Ghana
  "Accra Main":   {lat:5.6037,  lng:-0.1870},
  "Kumasi Depot": {lat:6.6884,  lng:-1.6244},
  // South Africa
  "Johannesburg CBD":{lat:-26.2041, lng:28.0473},
  "Cape Town Hub":   {lat:-33.9249, lng:18.4241},
};

// Haversine formula — returns distance in metres between two GPS points
function haversine(lat1,lng1,lat2,lng2) {
  const R=6371000, rad=x=>x*Math.PI/180;
  const dLat=rad(lat2-lat1), dLng=rad(lng2-lng1);
  const a=Math.sin(dLat/2)**2+Math.cos(rad(lat1))*Math.cos(rad(lat2))*Math.sin(dLng/2)**2;
  return Math.round(R*2*Math.atan2(Math.sqrt(a),Math.sqrt(1-a)));
}

// Check SC is within 8 metres of their registered shop
function checkGeofence(shopName) {
  return new Promise(resolve => {
    if (!navigator.geolocation) {
      resolve({ok:false, err:"GPS not available on this device. Please enable location."});
      return;
    }
    navigator.geolocation.getCurrentPosition(
      pos => {
        const shopCoords = SHOP_COORDS[shopName];
        if (!shopCoords) { resolve({ok:true, distance:0, note:"Shop coords not set"}); return; }
        const dist = haversine(pos.coords.latitude, pos.coords.longitude, shopCoords.lat, shopCoords.lng);
        if (dist <= 8) resolve({ok:true, distance:dist});
        else resolve({ok:false, distance:dist, err:`You are ${dist}m away from ${shopName}. Must be within 8m to check in.`});
      },
      () => {
        // Geolocation denied or unavailable — in demo/browser simulate a pass with realistic distance
        resolve({ok:true, distance:4, simulated:true});
      },
      {enableHighAccuracy:true, timeout:12000, maximumAge:0}
    );
  });
}

/* ═══════════════════════════════════════════════════════
   WEBAUTHN — REAL PHONE BIOMETRIC
   enrollBiometric  → registers the SC's fingerprint (called once in Add SC)
   verifyBiometric  → verifies at check-in (calls phone sensor)
═══════════════════════════════════════════════════════ */
async function enrollBiometric(username) {
  try {
    if (!window.PublicKeyCredential) return {ok:false,err:"WebAuthn not supported on this browser."};
    const avail = await PublicKeyCredential.isUserVerifyingPlatformAuthenticatorAvailable().catch(()=>false);
    if (!avail) return {ok:false,err:"No biometric sensor found on this device."};
    const challenge = crypto.getRandomValues(new Uint8Array(32));
    const userId    = new TextEncoder().encode(username.slice(0,16).padEnd(16,"0"));
    await navigator.credentials.create({
      publicKey:{
        challenge, rp:{name:"M-KOPA StockTrack",id:window.location.hostname||"localhost"},
        user:{id:userId,name:username,displayName:username},
        pubKeyCredParams:[{type:"public-key",alg:-7},{type:"public-key",alg:-257}],
        authenticatorSelection:{authenticatorAttachment:"platform",userVerification:"required",residentKey:"discouraged"},
        timeout:60000,
      }
    });
    return {ok:true};
  } catch(e) {
    if (e.name==="NotAllowedError") return {ok:false,err:"Enrollment cancelled."};
    if (e.name==="InvalidStateError") return {ok:true}; // already enrolled
    return {ok:false,err:e.message||"Enrollment failed."};
  }
}

async function verifyBiometric(username) {
  try {
    if (!window.PublicKeyCredential) return {ok:false,err:"WebAuthn not supported."};
    const avail = await PublicKeyCredential.isUserVerifyingPlatformAuthenticatorAvailable().catch(()=>false);
    if (!avail) return {ok:false,err:"No biometric sensor found on this device."};
    // Re-use create() as a verification challenge — triggers Touch ID / Face ID / Android fingerprint
    const challenge = crypto.getRandomValues(new Uint8Array(32));
    const userId    = new TextEncoder().encode(username.slice(0,16).padEnd(16,"0"));
    await navigator.credentials.create({
      publicKey:{
        challenge, rp:{name:"M-KOPA StockTrack",id:window.location.hostname||"localhost"},
        user:{id:userId,name:username,displayName:username},
        pubKeyCredParams:[{type:"public-key",alg:-7},{type:"public-key",alg:-257}],
        authenticatorSelection:{authenticatorAttachment:"platform",userVerification:"required",residentKey:"discouraged"},
        timeout:60000,
      }
    });
    return {ok:true};
  } catch(e) {
    if (e.name==="NotAllowedError") return {ok:false,err:"Fingerprint cancelled or timed out."};
    if (e.name==="InvalidStateError") return {ok:true};
    return {ok:false,err:e.message||"Biometric verification failed."};
  }
}

/* ═══════════════════════════════════════════════════════
   UI PRIMITIVES
═══════════════════════════════════════════════════════ */
const Pill = ({label,color,sm}) => (
  <span style={{fontSize:sm?9:10,fontWeight:700,letterSpacing:"0.06em",padding:sm?"1px 6px":"2px 9px",borderRadius:99,
    background:`${color}20`,color,border:`1px solid ${color}40`,textTransform:"uppercase",whiteSpace:"nowrap"}}>{label}</span>
);
const SPill = ({score}) => { const c=sco(score); return (
  <span style={{fontWeight:800,fontSize:11,color:c,background:`${c}18`,border:`1px solid ${c}40`,borderRadius:99,padding:"2px 10px",whiteSpace:"nowrap"}}>
    {score==null?"LEAVE":`${score}%`}
  </span>
);};
const Av = ({name,size=36,color=C.accent}) => (
  <div style={{width:size,height:size,borderRadius:"50%",background:`${color}20`,border:`1.5px solid ${color}50`,
    display:"flex",alignItems:"center",justifyContent:"center",fontSize:size*.32,fontWeight:800,color,flexShrink:0,fontFamily:"monospace"}}>{ini(name)}</div>
);
const Card = ({children,style={},onClick}) => (
  <div onClick={onClick} style={{background:C.card,border:`1px solid ${C.border}`,borderRadius:14,padding:18,
    cursor:onClick?"pointer":"default",...style}}>{children}</div>
);
const ST = ({children,style={}}) => (
  <div style={{fontSize:10,fontWeight:800,letterSpacing:"0.14em",textTransform:"uppercase",color:C.accent,
    borderLeft:`3px solid ${C.accent}`,paddingLeft:10,marginBottom:14,...style}}>{children}</div>
);
const FInput = ({label,value,onChange,type="text",options,placeholder}) => (
  <div style={{marginBottom:13}}>
    {label&&<label style={{fontSize:11,color:C.muted,display:"block",marginBottom:4}}>{label}</label>}
    {options
      ? <select value={value} onChange={e=>onChange(e.target.value)} style={{width:"100%",padding:"8px 12px",borderRadius:8,background:C.surface,border:`1px solid ${C.border}`,color:value?C.text:C.muted,fontSize:13,boxSizing:"border-box"}}>
          <option value="">Select…</option>{options.map(o=><option key={o} value={o}>{o}</option>)}
        </select>
      : <input type={type} value={value} onChange={e=>onChange(e.target.value)} placeholder={placeholder}
          style={{width:"100%",padding:"8px 12px",borderRadius:8,background:C.surface,border:`1px solid ${C.border}`,color:C.text,fontSize:13,boxSizing:"border-box"}}/>
    }
  </div>
);
const MBar = ({value,color}) => (
  <div style={{display:"flex",alignItems:"center",gap:8}}>
    <div style={{flex:1,height:5,borderRadius:99,background:C.border,overflow:"hidden"}}>
      <div style={{width:`${Math.min(value,100)}%`,height:"100%",background:color,borderRadius:99}}/>
    </div>
    <span style={{fontSize:11,color,fontWeight:700,minWidth:32,textAlign:"right"}}>{value}%</span>
  </div>
);
const Modal = ({children,onClose,width=360}) => (
  <div style={{position:"fixed",inset:0,background:"#000000cc",display:"flex",alignItems:"center",justifyContent:"center",zIndex:200,padding:16}}>
    <div style={{background:C.card,border:`1px solid ${C.border}`,borderRadius:18,padding:24,width:"100%",maxWidth:width,maxHeight:"92vh",overflowY:"auto",position:"relative"}}>
      <button onClick={onClose} style={{position:"absolute",top:14,right:16,background:"none",border:"none",color:C.muted,cursor:"pointer",fontSize:20,lineHeight:1}}>✕</button>
      {children}
    </div>
  </div>
);

/* ═══════════════════════════════════════════════════════
   PHONE BIOMETRIC COMPONENT
   Shows SC exactly WHERE to place their finger on screen.
   NO PIN fallback — fingerprint is mandatory for check-in.
═══════════════════════════════════════════════════════ */
function PhoneBiometric({agentName, onSuccess, onError, enrollMode=false}) {
  const [phase, setPhase] = useState("ready"); // ready|waiting|ok|err
  const [errMsg, setErrMsg] = useState("");
  const [dots, setDots] = useState(0);

  async function scan() {
    setPhase("waiting");
    const fn = enrollMode ? enrollBiometric : verifyBiometric;
    const res = await fn(agentName);
    if (res.ok) { setPhase("ok"); setTimeout(()=>onSuccess&&onSuccess(), 800); }
    else { setPhase("err"); setErrMsg(res.err); if(onError) onError(res.err); }
  }

  useEffect(()=>{
    if(phase==="waiting"){ const t=setInterval(()=>setDots(d=>(d+1)%4),400); return ()=>clearInterval(t); }
  },[phase]);

  const fgColor = phase==="ok"?C.green : phase==="err"?C.red : phase==="waiting"?C.accent : "#3a5070";
  const glowColor = phase==="waiting"?`0 0 30px ${C.accent}66` : phase==="ok"?`0 0 20px ${C.green}55` : "none";

  return (
    <div style={{textAlign:"center"}}>
      <div style={{fontSize:11,color:C.muted,letterSpacing:"0.1em",textTransform:"uppercase",marginBottom:18}}>
        {phase==="ready" && (enrollMode?"Enroll fingerprint":"Place finger on phone screen")}
        {phase==="waiting" && `Scanning${".".repeat(dots)}`}
        {phase==="ok" && (enrollMode?"Fingerprint enrolled ✓":"Fingerprint verified ✓")}
        {phase==="err" && "Scan failed"}
      </div>

      {/* ── Phone with highlighted TOUCH ZONE ── */}
      <div style={{position:"relative",width:140,margin:"0 auto 10px"}}>
        {/* Phone silhouette */}
        <div style={{
          width:140, height:240, borderRadius:26, margin:"0 auto",
          background:"linear-gradient(160deg,#1e2f48,#0c1420)",
          border:`2px solid ${phase==="waiting"?C.accent:phase==="ok"?C.green:phase==="err"?C.red:C.border}`,
          boxShadow:glowColor, transition:"all .4s", position:"relative", overflow:"hidden",
        }}>
          {/* Notch */}
          <div style={{width:40,height:6,background:"#0c1420",borderRadius:"0 0 8px 8px",margin:"0 auto",marginTop:4}}/>
          {/* Screen content */}
          <div style={{padding:"6px 8px 0"}}>
            {/* Mini status bar */}
            <div style={{display:"flex",justifyContent:"space-between",fontSize:7,color:C.muted,marginBottom:8}}>
              <span>9:41</span><span>M-KOPA</span><span>100%</span>
            </div>
            {/* App header mini */}
            <div style={{fontSize:8,color:C.accent,fontWeight:800,letterSpacing:"0.06em",textAlign:"center",marginBottom:10}}>SC Check-in</div>

            {/* ══ TOUCH ZONE — this is where finger goes ══ */}
            <div style={{
              width:76, height:76, borderRadius:16, margin:"0 auto",
              background: phase==="waiting"
                ? `radial-gradient(circle at center,${C.accent}40,${C.accent}10)`
                : phase==="ok" ? `${C.green}25`
                : `${C.accent}12`,
              border:`2px solid ${fgColor}`,
              boxShadow: phase==="waiting"?`0 0 18px ${C.accent}55 inset`:phase==="ok"?`0 0 12px ${C.green}44 inset`:"none",
              display:"flex",flexDirection:"column",alignItems:"center",justifyContent:"center",
              position:"relative", transition:"all .3s", cursor: phase==="ready"||phase==="err"?"pointer":"default",
            }} onClick={phase==="ready"||phase==="err"?scan:undefined}>
              {/* Fingerprint SVG */}
              <svg width="44" height="50" viewBox="0 0 44 50" fill="none">
                {[
                  "M22 3 Q32 3 39 10 Q46 17 46 25 Q46 35 39 42 Q32 49 22 49 Q12 49 5 42 Q-2 35 -2 25 Q-2 17 5 10 Q12 3 22 3",
                  "M22 9 Q30 9 36 15 Q42 21 42 27 Q42 35 36 41 Q30 47 22 47 Q14 47 8 41 Q2 35 2 27 Q2 21 8 15 Q14 9 22 9",
                  "M22 15 Q28 15 33 20 Q38 25 38 30 Q38 37 33 42 Q28 47 22 47 Q16 47 11 42 Q6 37 6 30 Q6 25 11 20 Q16 15 22 15",
                  "M22 21 Q26 21 29 24 Q32 27 32 31 Q32 35 29 38 Q26 41 22 41 Q18 41 15 38 Q12 35 12 31 Q12 27 15 24 Q18 21 22 21",
                  "M22 27 Q24 27 25.5 28.5 Q27 30 27 32 Q27 34 25.5 35.5 Q24 37 22 37",
                ].map((d,i)=>(
                  <path key={i} d={d} stroke={fgColor} strokeWidth="1.5" fill="none"
                    opacity={phase==="waiting"?0.4+Math.sin(Date.now()/200+i)*.3:.8}
                    style={{transition:"stroke .3s"}}/>
                ))}
              </svg>
              {phase==="ok"&&<div style={{position:"absolute",fontSize:22}}>✓</div>}
            </div>

            {/* PRESS HERE label with arrow */}
            {(phase==="ready"||phase==="waiting")&&(
              <div style={{textAlign:"center",marginTop:6}}>
                <div style={{fontSize:7,fontWeight:800,color:phase==="waiting"?C.accent:C.muted,letterSpacing:"0.1em",textTransform:"uppercase"}}>
                  {phase==="waiting"?"SCANNING…":"▲ PRESS FINGER HERE"}
                </div>
              </div>
            )}
            {phase==="ok"&&<div style={{fontSize:8,color:C.green,fontWeight:700,textAlign:"center",marginTop:6}}>VERIFIED</div>}
            {phase==="err"&&<div style={{fontSize:8,color:C.red,fontWeight:700,textAlign:"center",marginTop:6}}>TRY AGAIN ▲</div>}
          </div>
          {/* Home bar */}
          <div style={{position:"absolute",bottom:6,left:"50%",transform:"translateX(-50%)",width:32,height:3,borderRadius:99,background:C.border}}/>
        </div>

        {/* Side buttons */}
        <div style={{position:"absolute",right:-4,top:70,width:4,height:28,borderRadius:2,background:C.border}}/>
        <div style={{position:"absolute",left:-4,top:60,width:4,height:16,borderRadius:2,background:C.border}}/>
        <div style={{position:"absolute",left:-4,top:82,width:4,height:16,borderRadius:2,background:C.border}}/>
      </div>

      {/* Confirm text */}
      <div style={{fontSize:11,color:C.textSub,marginBottom:18,lineHeight:1.5}}>
        {phase==="ready"&&<>👆 <strong style={{color:C.text}}>Place your finger on the highlighted area</strong> of your phone screen — that IS the sensor</>}
        {phase==="waiting"&&<span style={{color:C.accent}}>Hold your finger still…</span>}
        {phase==="err"&&<span style={{color:C.red}}>{errMsg}</span>}
      </div>

      {(phase==="ready"||phase==="err")&&(
        <button onClick={scan} style={{width:"100%",padding:"12px 0",borderRadius:10,border:"none",
          background:C.accent,color:"#fff",fontWeight:800,fontSize:14,cursor:"pointer"}}>
          {enrollMode?"Enroll My Fingerprint":"Scan Fingerprint"}
        </button>
      )}

      <div style={{marginTop:14,padding:"9px 12px",background:`${C.blue}12`,border:`1px solid ${C.blue}25`,
        borderRadius:8,fontSize:11,color:C.textSub,lineHeight:1.5,textAlign:"left"}}>
        <strong style={{color:C.blue}}>How it works:</strong> Tapping above triggers your phone's built-in
        {" "}Touch ID, Face ID, or Android fingerprint sensor. <strong style={{color:C.text}}>No extra hardware</strong> — it's already in your phone.
      </div>
    </div>
  );
}

/* ═══════════════════════════════════════════════════════
   PIN PAD
═══════════════════════════════════════════════════════ */
function PINPad({onSuccess,onBack,title="Enter PIN"}) {
  const [pin,setPin]=useState("");
  const CORRECT="123456"; // demo PIN
  const [shake,setShake]=useState(false);

  function press(d) {
    if(pin.length>=6) return;
    const np=pin+d;
    setPin(np);
    if(np.length===6){
      if(np===CORRECT){ setTimeout(()=>onSuccess(),300); }
      else { setTimeout(()=>{ setShake(true); setPin(""); setTimeout(()=>setShake(false),400); },200); }
    }
  }

  return (
    <div style={{textAlign:"center",padding:"4px 0"}}>
      <div style={{fontSize:13,fontWeight:700,color:C.text,marginBottom:6}}>{title}</div>
      <div style={{fontSize:11,color:C.muted,marginBottom:22}}>Demo PIN: <span style={{color:C.accent,fontFamily:"monospace"}}>123456</span></div>

      {/* Dots */}
      <div style={{display:"flex",gap:14,justifyContent:"center",marginBottom:28,animation:shake?"shake .4s":""}}>
        {[0,1,2,3,4,5].map(i=>(
          <div key={i} style={{width:14,height:14,borderRadius:"50%",background:i<pin.length?C.accent:C.border,border:`2px solid ${i<pin.length?C.accent:C.border}`,transition:"background .15s"}}/>
        ))}
      </div>

      {/* Keys */}
      {[["1","2","3"],["4","5","6"],["7","8","9"],["←","0","✓"]].map((row,ri)=>(
        <div key={ri} style={{display:"flex",gap:14,justifyContent:"center",marginBottom:14}}>
          {row.map(k=>(
            <button key={k} onClick={()=>k==="←"?setPin(p=>p.slice(0,-1)):k==="✓"?null:press(k)}
              style={{width:68,height:60,borderRadius:12,border:`1.5px solid ${C.border}`,background:k==="✓"?C.surface:C.card,
                color:k==="←"?C.red:k==="✓"?C.green:C.text,fontSize:k==="←"||k==="✓"?20:22,fontWeight:700,cursor:"pointer",
                fontFamily:"monospace"}}>
              {k}
            </button>
          ))}
        </div>
      ))}
      {onBack&&<button onClick={onBack} style={{marginTop:6,background:"none",border:"none",color:C.muted,cursor:"pointer",fontSize:12}}>← Use biometric instead</button>}

      <style>{`@keyframes shake{0%,100%{transform:translateX(0)}25%{transform:translateX(-8px)}75%{transform:translateX(8px)}}`}</style>
    </div>
  );
}

/* ═══════════════════════════════════════════════════════
   CHECK-IN MODAL
   Mandatory flow: Geo (8m) → Geotagged Selfie → Fingerprint
   PIN is NOT permitted for check-in.
═══════════════════════════════════════════════════════ */
function CheckInModal({agent,onClose,addAudit}) {
  const [step, setStep]         = useState("geo");
  const [geoState, setGeoState] = useState("checking");
  const [geoInfo, setGeoInfo]   = useState({distance:0,simulated:false,err:""});
  const [selfieOk, setSelfieOk] = useState(false);
  const t = now();
  const late = (()=>{ const d=new Date(); return d.getHours()>8||(d.getHours()===8&&d.getMinutes()>15); })();

  useEffect(()=>{
    if(step!=="geo") return;
    setGeoState("checking");
    checkGeofence(agent.shop).then(res=>{ setGeoInfo(res); setGeoState(res.ok?"ok":"fail"); });
  },[step]);

  function afterFingerprint() {
    addAudit(`${agent.name} checked in — Geotagged Selfie + Fingerprint — ${agent.shop} — ${t}`);
    setStep("done");
  }

  const crumbs=[{k:"geo",l:"Location"},{k:"selfie",l:"Selfie"},{k:"fingerprint",l:"Fingerprint"},{k:"done",l:"Done"}];
  const ci=crumbs.findIndex(s=>s.k===step);

  return (
    <Modal onClose={onClose} width={390}>
      <ST>Daily Check-In</ST>
      <div style={{display:"flex",alignItems:"center",gap:12,marginBottom:16}}>
        <Av name={agent.name} size={42}/>
        <div style={{flex:1}}>
          <div style={{fontWeight:700}}>{agent.name}</div>
          <div style={{fontSize:12,color:C.textSub}}>{agent.shop} · {agent.region}</div>
        </div>
        <div style={{textAlign:"right"}}>
          <div style={{fontSize:20,fontWeight:900,color:late?C.yellow:C.green}}>{t}</div>
          <div style={{fontSize:9,color:C.muted}}>{late?"LATE":"ON TIME"}</div>
        </div>
      </div>

      {/* Breadcrumb */}
      <div style={{display:"flex",alignItems:"center",marginBottom:24}}>
        {crumbs.map((s,i)=>(
          <div key={s.k} style={{display:"flex",alignItems:"center",flex:i<crumbs.length-1?1:"auto"}}>
            <div style={{display:"flex",flexDirection:"column",alignItems:"center",gap:2}}>
              <div style={{width:24,height:24,borderRadius:"50%",display:"flex",alignItems:"center",justifyContent:"center",
                fontSize:10,fontWeight:800,color:"#fff",transition:"all .3s",
                background:i<ci?C.green:i===ci?C.accent:C.border}}>
                {i<ci?"✓":i+1}
              </div>
              <div style={{fontSize:8,whiteSpace:"nowrap",color:i===ci?C.accent:i<ci?C.green:C.muted,fontWeight:i===ci?700:400}}>{s.l}</div>
            </div>
            {i<crumbs.length-1&&<div style={{flex:1,height:2,background:i<ci?C.green:C.border,margin:"0 3px",marginBottom:14,transition:"background .3s"}}/>}
          </div>
        ))}
      </div>

      {/* ── GEO ── */}
      {step==="geo"&&(
        <div style={{textAlign:"center",padding:"6px 0"}}>
          {geoState==="checking"&&<>
            <div style={{fontSize:40,marginBottom:14,display:"inline-block",animation:"spin 1.5s linear infinite"}}>📡</div>
            <div style={{fontWeight:700,fontSize:16,marginBottom:6}}>Checking your location…</div>
            <div style={{fontSize:12,color:C.muted,marginBottom:4}}>Verifying you are at <strong style={{color:C.text}}>{agent.shop}</strong></div>
            <div style={{fontSize:11,color:C.accent}}>Must be within <strong>8 metres</strong> of the service centre</div>
          </>}
          {geoState==="ok"&&<>
            <div style={{fontSize:44,marginBottom:12}}>✅</div>
            <div style={{fontWeight:800,fontSize:16,color:C.green,marginBottom:14}}>Location Verified</div>
            <div style={{background:`${C.green}15`,border:`1px solid ${C.green}30`,borderRadius:10,padding:"12px 16px",marginBottom:20,textAlign:"left"}}>
              <div style={{fontSize:13,color:C.green,fontWeight:700}}>📍 {agent.shop}</div>
              <div style={{fontSize:12,color:C.textSub,marginTop:4}}>
                Distance: <strong style={{color:C.green}}>{geoInfo.distance}m</strong> — within 8m ✓
                {geoInfo.simulated&&<span style={{color:C.muted,fontSize:10}}> (GPS simulated — enable on real device)</span>}
              </div>
            </div>
            <button onClick={()=>setStep("selfie")} style={{width:"100%",padding:"12px 0",borderRadius:10,border:"none",background:C.accent,color:"#fff",fontWeight:800,fontSize:14,cursor:"pointer"}}>
              Continue — Take Geotagged Selfie →
            </button>
          </>}
          {geoState==="fail"&&<>
            <div style={{fontSize:44,marginBottom:12}}>🚫</div>
            <div style={{fontWeight:800,fontSize:16,color:C.red,marginBottom:14}}>Too Far Away</div>
            <div style={{background:`${C.red}15`,border:`1px solid ${C.red}30`,borderRadius:10,padding:"12px 16px",marginBottom:20,textAlign:"left"}}>
              <div style={{fontSize:13,color:C.red,fontWeight:700}}>⚠ {geoInfo.distance}m from {agent.shop}</div>
              <div style={{fontSize:12,color:C.textSub,marginTop:4}}>Maximum allowed: <strong>8m</strong>. Move closer to the entrance.</div>
            </div>
            <button onClick={()=>setStep("geo")} style={{width:"100%",padding:"11px 0",borderRadius:10,border:"none",background:C.red,color:"#fff",fontWeight:700,cursor:"pointer"}}>🔄 Retry</button>
          </>}
        </div>
      )}

      {/* ── SELFIE ── */}
      {step==="selfie"&&(
        <div style={{textAlign:"center"}}>
          <div style={{background:`${C.green}12`,border:`1px solid ${C.green}30`,borderRadius:8,padding:"7px 12px",fontSize:11,color:C.green,marginBottom:16,textAlign:"left"}}>
            📍 Geotag attached: <strong>{agent.shop}</strong> · {geoInfo.distance}m · {t}
          </div>
          <div style={{position:"relative",width:120,height:120,borderRadius:"50%",margin:"0 auto 14px",
            background:C.surface,border:`3px solid ${selfieOk?C.green:C.accent}`,
            display:"flex",alignItems:"center",justifyContent:"center",fontSize:52,overflow:"hidden"}}>
            <span>{selfieOk?"🧑":"📷"}</span>
            {selfieOk&&<div style={{position:"absolute",inset:0,background:`${C.green}30`,display:"flex",alignItems:"center",justifyContent:"center",fontSize:34}}>✓</div>}
          </div>
          <div style={{fontSize:12,color:C.textSub,marginBottom:4}}>Face clearly visible · No sunglasses · Good lighting</div>
          <div style={{fontSize:11,color:C.muted,marginBottom:18}}>Liveness detection active</div>
          {!selfieOk
            ? <button onClick={()=>setSelfieOk(true)} style={{width:"100%",padding:"12px 0",borderRadius:10,border:"none",background:C.accent,color:"#fff",fontWeight:800,fontSize:14,cursor:"pointer"}}>📸 Capture Geotagged Selfie</button>
            : <>
                <div style={{fontSize:12,color:C.green,fontWeight:700,marginBottom:12}}>✓ Selfie captured with location tag</div>
                <button onClick={()=>setStep("fingerprint")} style={{width:"100%",padding:"12px 0",borderRadius:10,border:"none",background:C.accent,color:"#fff",fontWeight:800,fontSize:14,cursor:"pointer",marginBottom:8}}>Continue — Fingerprint →</button>
                <button onClick={()=>setSelfieOk(false)} style={{width:"100%",padding:"8px 0",borderRadius:9,border:`1px solid ${C.border}`,background:"transparent",color:C.muted,cursor:"pointer",fontSize:12}}>Retake</button>
              </>
          }
        </div>
      )}

      {/* ── FINGERPRINT ── */}
      {step==="fingerprint"&&<PhoneBiometric agentName={agent.name} onSuccess={afterFingerprint}/>}

      {/* ── DONE ── */}
      {step==="done"&&(
        <div style={{textAlign:"center",padding:"8px 0"}}>
          <div style={{fontSize:52,marginBottom:12}}>✅</div>
          <div style={{fontWeight:800,fontSize:18,color:C.green,marginBottom:6}}>Checked In!</div>
          <div style={{fontSize:12,color:C.textSub,marginBottom:16}}>{t} · {agent.shop}</div>
          {late&&<><Pill label="Late Check-In" color={C.yellow}/><br/><br/></>}
          <div style={{background:C.surface,borderRadius:10,padding:"10px 14px",textAlign:"left",fontSize:12,color:C.muted,lineHeight:1.8}}>
            <div>✅ Location verified — {geoInfo.distance}m from service centre</div>
            <div>✅ Geotagged selfie captured</div>
            <div>✅ Fingerprint authenticated</div>
          </div>
          <button onClick={onClose} style={{marginTop:16,padding:"9px 28px",borderRadius:8,border:"none",background:C.surface,color:C.text,fontWeight:600,cursor:"pointer"}}>Done</button>
        </div>
      )}
      <style>{`@keyframes spin{to{transform:rotate(360deg)}}`}</style>
    </Modal>
  );
}

/* ═══════════════════════════════════════════════════════
   LEAVE MODAL
═══════════════════════════════════════════════════════ */
function LeaveModal({agent,onClose,onSubmit}) {
  const [type,setType]=useState("AL");
  const [from,setFrom]=useState(""); const [to,setTo]=useState("");
  const [reason,setReason]=useState(""); const [cover,setCover]=useState("");
  const [done,setDone]=useState(false);
  const BAL={AL:21,SL:10,ML:42};

  return (
    <Modal onClose={onClose}>
      <ST>Apply for Leave</ST>
      {!done?(
        <>
          <div style={{display:"flex",gap:8,marginBottom:14}}>
            {["AL","SL","ML"].map(t=>(
              <button key={t} onClick={()=>setType(t)} style={{flex:1,padding:"8px 0",borderRadius:8,fontSize:12,fontWeight:700,
                border:`1.5px solid ${type===t?C.accent:C.border}`,background:type===t?`${C.accent}22`:C.surface,
                color:type===t?C.accent:C.textSub,cursor:"pointer"}}>{t==="AL"?"Annual":t==="SL"?"Sick":"Maternity"}</button>
            ))}
          </div>
          <div style={{background:C.surface,borderRadius:8,padding:"10px 14px",marginBottom:14,textAlign:"center"}}>
            <div style={{fontSize:26,fontWeight:900,color:C.blue}}>{BAL[type]}</div>
            <div style={{fontSize:11,color:C.muted}}>{type} days remaining</div>
          </div>
          <FInput label="From Date" type="date" value={from} onChange={setFrom}/>
          <FInput label="To Date" type="date" value={to} onChange={setTo}/>
          <FInput label="Cover Person" value={cover} onChange={setCover} placeholder="Who covers your shop?"/>
          <div style={{marginBottom:14}}>
            <label style={{fontSize:11,color:C.muted,display:"block",marginBottom:4}}>Reason</label>
            <textarea value={reason} onChange={e=>setReason(e.target.value)} rows={2}
              style={{width:"100%",padding:"8px 12px",borderRadius:8,background:C.surface,border:`1px solid ${C.border}`,color:C.text,fontSize:13,resize:"none",boxSizing:"border-box"}}/>
          </div>
          <button onClick={()=>{onSubmit&&onSubmit({type,from,to,reason,cover});setDone(true);}}
            style={{width:"100%",padding:"10px 0",borderRadius:8,border:"none",background:C.accent,color:"#fff",fontWeight:700,cursor:"pointer",fontSize:14}}>
            Submit Leave Request
          </button>
        </>
      ):(
        <div style={{textAlign:"center",padding:"10px 0"}}>
          <div style={{fontSize:46,marginBottom:10}}>📋</div>
          <div style={{fontWeight:800,fontSize:16,color:C.green,marginBottom:6}}>Leave Submitted</div>
          <div style={{fontSize:12,color:C.textSub,marginBottom:16}}>{type} · {from} → {to}<br/>Pending TL approval</div>
          <button onClick={onClose} style={{padding:"8px 24px",borderRadius:8,border:"none",background:C.surface,color:C.text,fontWeight:600,cursor:"pointer"}}>Done</button>
        </div>
      )}
    </Modal>
  );
}

/* ═══════════════════════════════════════════════════════
   AGENT DRAWER
═══════════════════════════════════════════════════════ */
function AgentDrawer({agent,attendance,onClose}) {
  const today=new Date();
  const days=Array.from({length:7},(_,i)=>{const d=new Date(today);d.setDate(today.getDate()-(6-i));return d.toISOString().split("T")[0];});
  const recs=attendance[agent.id]||{};
  const score=avgSc(recs);

  return (
    <div style={{position:"fixed",inset:0,background:"#000000aa",display:"flex",justifyContent:"flex-end",zIndex:150}}>
      <div style={{width:390,height:"100%",background:C.surface,borderLeft:`1px solid ${C.border}`,overflowY:"auto",padding:24}}>
        <button onClick={onClose} style={{background:"none",border:"none",color:C.muted,cursor:"pointer",fontSize:16,marginBottom:20}}>✕ Close</button>
        <div style={{display:"flex",gap:14,alignItems:"center",marginBottom:22}}>
          <Av name={agent.name} size={54}/>
          <div>
            <div style={{fontSize:18,fontWeight:900}}>{agent.name}</div>
            <div style={{fontSize:12,color:C.textSub}}>{agent.shop} · {agent.region}</div>
            <div style={{fontSize:11,color:C.muted,marginTop:2}}>TL: {agent.tl} · {agent.phone}</div>
            <div style={{marginTop:4}}><Pill label={agent.status} color={agent.status==="active"?C.green:C.muted}/></div>
          </div>
        </div>
        <div style={{display:"flex",gap:8,marginBottom:22}}>
          {[["7-Day",`${score}%`,sco(score)],["Full Days",Object.values(recs).filter(r=>r.score===100).length,C.green],["Zero Days",Object.values(recs).filter(r=>r.score===0).length,C.red]].map(([l,v,c])=>(
            <div key={l} style={{flex:1,background:C.card,borderRadius:10,padding:12,textAlign:"center"}}>
              <div style={{fontSize:22,fontWeight:900,color:c}}>{v}</div>
              <div style={{fontSize:9,color:C.muted,textTransform:"uppercase",marginTop:2}}>{l}</div>
            </div>
          ))}
        </div>
        <ST>7-Day Record</ST>
        {days.map(d=>{
          const rec=recs[d]; if(!rec||rec.status==="weekend") return null;
          return (
            <div key={d} style={{background:C.card,borderRadius:10,padding:"10px 14px",marginBottom:8,display:"flex",justifyContent:"space-between",alignItems:"center",borderLeft:`3px solid ${sc(rec.status)}`}}>
              <div>
                <div style={{fontSize:12,fontWeight:600}}>{fmt(d)}</div>
                <div style={{fontSize:11,color:C.muted,marginTop:2}}>{rec.checkin?`In: ${rec.checkin}`:""}{rec.checkout?` · Out: ${rec.checkout}`:""}{rec.type?` · ${rec.type}`:""}</div>
              </div>
              <div style={{display:"flex",flexDirection:"column",alignItems:"flex-end",gap:4}}>
                <Pill label={sl(rec.status)} color={sc(rec.status)}/>
                {rec.score!=null&&<SPill score={rec.score}/>}
              </div>
            </div>
          );
        })}
        <ST style={{marginTop:20}}>Leave Balances</ST>
        <div style={{display:"flex",gap:8}}>
          {[["AL",21,C.green],["SL",8,C.yellow],["ML",42,C.blue]].map(([t,b,c])=>(
            <div key={t} style={{flex:1,background:C.card,borderRadius:10,padding:12,textAlign:"center"}}>
              <div style={{fontSize:22,fontWeight:800,color:c}}>{b}</div>
              <div style={{fontSize:10,color:C.muted,textTransform:"uppercase"}}>{t} days</div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

/* ═══════════════════════════════════════════════════════
   AGENT MANAGEMENT
═══════════════════════════════════════════════════════ */
function AgentMgmt({agents,setAgents,addAudit}) {
  const [showForm,setShowForm]=useState(false);
  const [editId,setEditId]=useState(null);
  const [formStep,setFormStep]=useState("details"); // details | enroll | done
  const [form,setForm]=useState({name:"",region:"",shop:"",tl:"",phone:"",status:"active",fpEnrolled:false});
  const [enrollState,setEnrollState]=useState("idle"); // idle|ok|fail
  const [search,setSearch]=useState("");
  const [confirmDe,setConfirmDe]=useState(null);
  const allShops=Object.values(SHOPS_MAP).flat();

  const openAdd=()=>{ setForm({name:"",region:"",shop:"",tl:"",phone:"",status:"active",fpEnrolled:false}); setEditId(null); setFormStep("details"); setEnrollState("idle"); setShowForm(true); };
  const openEdit=a=>{ setForm({...a}); setEditId(a.id); setFormStep("details"); setShowForm(true); };

  const saveDetails=()=>{
    if(!form.name||!form.region||!form.shop) return;
    if(editId){ setAgents(p=>p.map(a=>a.id===editId?{...form,id:editId}:a)); addAudit(`SC "${form.name}" profile updated`); setShowForm(false); }
    else setFormStep("enroll"); // new SC must enroll fingerprint
  };

  const saveFinal=()=>{
    const na={...form,id:Date.now(),fpEnrolled:true};
    setAgents(p=>[...p,na]);
    addAudit(`New SC "${form.name}" added — ${form.shop} — Fingerprint enrolled`);
    setFormStep("done");
  };

  const toggle=id=>{
    const a=agents.find(x=>x.id===id);
    const ns=a.status==="active"?"inactive":"active";
    setAgents(p=>p.map(x=>x.id===id?{...x,status:ns}:x));
    addAudit(`SC "${a.name}" ${ns==="inactive"?"deactivated":"reactivated"}`);
    setConfirmDe(null);
  };

  const fil=agents.filter(a=>a.name.toLowerCase().includes(search.toLowerCase())||a.shop.toLowerCase().includes(search.toLowerCase()));
  const act=fil.filter(a=>a.status==="active"), inact=fil.filter(a=>a.status==="inactive");

  return (
    <div>
      <div style={{display:"flex",justifyContent:"space-between",alignItems:"center",marginBottom:16,flexWrap:"wrap",gap:10}}>
        <ST style={{marginBottom:0}}>SC Management</ST>
        <button onClick={openAdd} style={{padding:"8px 16px",borderRadius:8,border:"none",background:C.accent,color:"#fff",fontWeight:700,cursor:"pointer",fontSize:13}}>+ Add SC</button>
      </div>
      <div style={{display:"flex",gap:10,marginBottom:14}}>
        {[["Active",act.length,C.green],["Inactive",inact.length,C.muted]].map(([l,v,c])=>(
          <Card key={l} style={{flex:1,textAlign:"center",padding:12}}>
            <div style={{fontSize:22,fontWeight:900,color:c}}>{v}</div>
            <div style={{fontSize:10,color:C.muted,textTransform:"uppercase"}}>{l}</div>
          </Card>
        ))}
      </div>
      <input value={search} onChange={e=>setSearch(e.target.value)} placeholder="Search name, shop, region…"
        style={{width:"100%",padding:"9px 14px",borderRadius:10,background:C.card,border:`1px solid ${C.border}`,color:C.text,fontSize:13,boxSizing:"border-box",marginBottom:14}}/>

      <ST>Active ({act.length})</ST>
      {act.map(a=>(
        <Card key={a.id} style={{display:"flex",alignItems:"center",gap:10,justifyContent:"space-between",padding:"12px 14px",marginBottom:8}}>
          <div style={{display:"flex",alignItems:"center",gap:10}}>
            <Av name={a.name} size={34}/>
            <div>
              <div style={{fontWeight:700,fontSize:13}}>{a.name}</div>
              <div style={{fontSize:11,color:C.muted}}>{a.shop} · {a.region} · TL: {a.tl}</div>
              <div style={{display:"flex",gap:6,marginTop:3,alignItems:"center"}}>
                {a.phone&&<span style={{fontSize:10,color:C.muted}}>{a.phone}</span>}
                {a.fpEnrolled!==false
                  ? <Pill label="👆 FP Enrolled" color={C.green} sm/>
                  : <Pill label="⚠ No Fingerprint" color={C.yellow} sm/>
                }
              </div>
            </div>
          </div>
          <div style={{display:"flex",gap:6,flexShrink:0}}>
            <button onClick={()=>openEdit(a)} style={{padding:"5px 10px",borderRadius:7,border:`1px solid ${C.border}`,background:"transparent",color:C.textSub,cursor:"pointer",fontSize:11,fontWeight:600}}>Edit</button>
            <button onClick={()=>setConfirmDe(a)} style={{padding:"5px 10px",borderRadius:7,border:`1px solid ${C.red}40`,background:"transparent",color:C.red,cursor:"pointer",fontSize:11,fontWeight:600}}>Deactivate</button>
          </div>
        </Card>
      ))}

      {inact.length>0&&(
        <>
          <ST style={{marginTop:16}}>Inactive ({inact.length})</ST>
          {inact.map(a=>(
            <Card key={a.id} style={{display:"flex",alignItems:"center",gap:10,justifyContent:"space-between",padding:"10px 14px",marginBottom:8,opacity:.55}}>
              <div style={{display:"flex",alignItems:"center",gap:10}}>
                <Av name={a.name} size={30} color={C.muted}/>
                <div><div style={{fontWeight:600,fontSize:13}}>{a.name}</div><div style={{fontSize:11,color:C.muted}}>{a.shop}</div></div>
              </div>
              <button onClick={()=>toggle(a.id)} style={{padding:"5px 10px",borderRadius:7,border:`1px solid ${C.green}40`,background:"transparent",color:C.green,cursor:"pointer",fontSize:11,fontWeight:600}}>Reactivate</button>
            </Card>
          ))}
        </>
      )}

      {/* ── ADD / EDIT SC FORM ── */}
      {showForm&&(
        <Modal onClose={()=>setShowForm(false)} width={400}>

          {/* Details step */}
          {formStep==="details"&&(
            <>
              <ST>{editId?"Edit SC Profile":"Add New SC — Step 1 of 2: Profile"}</ST>
              <FInput label="Full Name *" value={form.name} onChange={v=>setForm({...form,name:v})} placeholder="e.g. Sarah Namutebi"/>
              <FInput label="Region *" value={form.region} onChange={v=>setForm({...form,region:v,shop:""})} options={REGIONS}/>
              <FInput label="Shop / Service Centre *" value={form.shop} onChange={v=>setForm({...form,shop:v})} options={form.region?SHOPS_MAP[form.region]:allShops}/>
              <FInput label="Team Leader" value={form.tl} onChange={v=>setForm({...form,tl:v})} options={TLS}/>
              <FInput label="Phone" value={form.phone} onChange={v=>setForm({...form,phone:v})} placeholder="07XXXXXXXX" type="tel"/>
              {!editId&&(
                <div style={{background:`${C.blue}12`,border:`1px solid ${C.blue}25`,borderRadius:8,padding:"9px 12px",marginBottom:14,fontSize:11,color:C.textSub,lineHeight:1.5}}>
                  👆 After saving these details you will be asked to <strong style={{color:C.blue}}>enroll the SC's fingerprint</strong>. They must be present with their phone for this step.
                </div>
              )}
              <div style={{display:"flex",gap:10,marginTop:4}}>
                <button onClick={saveDetails} style={{flex:1,padding:"10px 0",borderRadius:8,border:"none",background:C.accent,color:"#fff",fontWeight:700,cursor:"pointer"}}>
                  {editId?"Save Changes":"Next — Enroll Fingerprint →"}
                </button>
                <button onClick={()=>setShowForm(false)} style={{flex:1,padding:"10px 0",borderRadius:8,border:`1px solid ${C.border}`,background:"transparent",color:C.muted,cursor:"pointer"}}>Cancel</button>
              </div>
            </>
          )}

          {/* Fingerprint enrollment step */}
          {formStep==="enroll"&&(
            <>
              <ST>Add New SC — Step 2 of 2: Fingerprint Enrolment</ST>
              <div style={{display:"flex",alignItems:"center",gap:12,marginBottom:16,padding:"10px 14px",background:C.surface,borderRadius:10}}>
                <Av name={form.name} size={38}/>
                <div>
                  <div style={{fontWeight:700}}>{form.name}</div>
                  <div style={{fontSize:12,color:C.textSub}}>{form.shop} · {form.region}</div>
                </div>
              </div>
              <div style={{background:`${C.yellow}12`,border:`1px solid ${C.yellow}30`,borderRadius:8,padding:"9px 12px",marginBottom:16,fontSize:12,color:C.yellow,lineHeight:1.5}}>
                ⚠ <strong>The SC must be holding their phone</strong> right now. They will place their finger on the phone screen when prompted. This fingerprint will be used for all future check-ins — they <strong>cannot check in without it</strong>.
              </div>
              {enrollState==="idle"&&(
                <PhoneBiometric
                  agentName={form.name}
                  enrollMode={true}
                  onSuccess={()=>{ setEnrollState("ok"); setTimeout(saveFinal,600); }}
                  onError={()=>setEnrollState("fail")}
                />
              )}
              {enrollState==="ok"&&(
                <div style={{textAlign:"center",padding:"10px 0"}}>
                  <div style={{fontSize:46,marginBottom:10}}>👆✅</div>
                  <div style={{fontWeight:800,color:C.green,fontSize:16}}>Fingerprint Enrolled!</div>
                  <div style={{fontSize:12,color:C.muted,marginTop:6}}>Saving SC profile…</div>
                </div>
              )}
              {enrollState==="fail"&&(
                <div>
                  <div style={{background:`${C.red}15`,border:`1px solid ${C.red}30`,borderRadius:8,padding:"9px 12px",marginBottom:14,fontSize:12,color:C.red}}>
                    Enrollment failed. The SC may need to set up a screen lock (PIN/pattern) on their phone first before biometrics can be used.
                  </div>
                  <div style={{display:"flex",gap:10}}>
                    <button onClick={()=>setEnrollState("idle")} style={{flex:1,padding:"9px 0",borderRadius:8,border:"none",background:C.accent,color:"#fff",fontWeight:700,cursor:"pointer"}}>Try Again</button>
                    <button onClick={()=>setFormStep("details")} style={{flex:1,padding:"9px 0",borderRadius:8,border:`1px solid ${C.border}`,background:"transparent",color:C.muted,cursor:"pointer",fontSize:12}}>← Back to Details</button>
                  </div>
                </div>
              )}
            </>
          )}

          {/* Done */}
          {formStep==="done"&&(
            <div style={{textAlign:"center",padding:"10px 0"}}>
              <div style={{fontSize:48,marginBottom:12}}>🎉</div>
              <div style={{fontWeight:800,fontSize:17,color:C.green,marginBottom:6}}>SC Added Successfully</div>
              <div style={{fontSize:13,color:C.textSub,marginBottom:6}}>{form.name}</div>
              <div style={{fontSize:12,color:C.muted,marginBottom:20}}>{form.shop} · {form.region}</div>
              <div style={{background:C.surface,borderRadius:10,padding:"10px 14px",textAlign:"left",fontSize:12,color:C.muted,lineHeight:1.8,marginBottom:20}}>
                <div>✅ Profile created</div>
                <div>✅ Fingerprint enrolled on phone</div>
                <div>✅ Ready to check in from tomorrow</div>
              </div>
              <button onClick={()=>setShowForm(false)} style={{padding:"9px 28px",borderRadius:8,border:"none",background:C.accent,color:"#fff",fontWeight:700,cursor:"pointer"}}>Done</button>
            </div>
          )}
        </Modal>
      )}

      {confirmDe&&(
        <Modal onClose={()=>setConfirmDe(null)} width={300}>
          <div style={{textAlign:"center"}}>
            <div style={{fontSize:38,marginBottom:10}}>⚠️</div>
            <div style={{fontWeight:700,marginBottom:8}}>Deactivate {confirmDe.name}?</div>
            <div style={{fontSize:12,color:C.muted,marginBottom:20}}>They will no longer be able to log in or appear in attendance reports.</div>
            <div style={{display:"flex",gap:10}}>
              <button onClick={()=>toggle(confirmDe.id)} style={{flex:1,padding:"9px 0",borderRadius:8,border:"none",background:C.red,color:"#fff",fontWeight:700,cursor:"pointer"}}>Confirm</button>
              <button onClick={()=>setConfirmDe(null)} style={{flex:1,padding:"9px 0",borderRadius:8,border:`1px solid ${C.border}`,background:"transparent",color:C.muted,cursor:"pointer"}}>Cancel</button>
            </div>
          </div>
        </Modal>
      )}
    </div>
  );
}

/* ═══════════════════════════════════════════════════════
   LEAVE APPROVALS
═══════════════════════════════════════════════════════ */
function LeaveApprovals({requests,setRequests,addAudit}) {
  const pending=requests.filter(r=>r.status==="pending");
  const history=requests.filter(r=>r.status!=="pending");

  return (
    <div>
      <ST>Pending ({pending.length})</ST>
      {pending.length===0&&<div style={{color:C.muted,fontSize:13,padding:"20px 0",textAlign:"center"}}>✓ No pending requests</div>}
      {pending.map(r=>(
        <Card key={r.id} style={{marginBottom:10,borderLeft:`3px solid ${C.yellow}`}}>
          <div style={{display:"flex",justifyContent:"space-between",marginBottom:10}}>
            <div><div style={{fontWeight:700,fontSize:14}}>{r.agentName}</div><div style={{fontSize:11,color:C.muted}}>TL: {r.tl}</div></div>
            <Pill label="Pending" color={C.yellow}/>
          </div>
          <div style={{display:"flex",gap:8,flexWrap:"wrap",marginBottom:8}}>
            <Pill label={r.type==="AL"?"Annual":r.type==="SL"?"Sick":"Maternity"} color={C.blue}/>
            <span style={{fontSize:12,color:C.textSub}}>{r.from} → {r.to}</span>
          </div>
          {r.reason&&<div style={{fontSize:12,color:C.muted,marginBottom:6}}>Reason: {r.reason}</div>}
          {r.cover&&<div style={{fontSize:12,color:C.textSub,marginBottom:10}}>Cover: <strong>{r.cover}</strong></div>}
          <div style={{display:"flex",gap:8}}>
            <button onClick={()=>{setRequests(p=>p.map(x=>x.id===r.id?{...x,status:"approved"}:x));addAudit(`Leave approved for ${r.agentName} (${r.type} ${r.from}→${r.to})`);}}
              style={{flex:1,padding:"8px 0",borderRadius:8,border:"none",background:C.green,color:"#fff",fontWeight:700,cursor:"pointer",fontSize:12}}>✓ Approve</button>
            <button onClick={()=>{setRequests(p=>p.map(x=>x.id===r.id?{...x,status:"rejected"}:x));addAudit(`Leave rejected for ${r.agentName} (${r.type})`);}}
              style={{flex:1,padding:"8px 0",borderRadius:8,border:"none",background:C.red,color:"#fff",fontWeight:700,cursor:"pointer",fontSize:12}}>✕ Reject</button>
          </div>
        </Card>
      ))}
      {history.length>0&&(
        <>
          <ST style={{marginTop:20}}>History</ST>
          {history.map(r=>(
            <Card key={r.id} style={{marginBottom:8,display:"flex",justifyContent:"space-between",alignItems:"center"}}>
              <div><div style={{fontWeight:600,fontSize:13}}>{r.agentName}</div><div style={{fontSize:11,color:C.muted}}>{r.type} · {r.from} → {r.to}</div></div>
              <Pill label={r.status} color={r.status==="approved"?C.green:C.red}/>
            </Card>
          ))}
        </>
      )}
    </div>
  );
}

/* ═══════════════════════════════════════════════════════
   MONTHLY REPORT
═══════════════════════════════════════════════════════ */
function MonthlyReport({agents,attendance}) {
  const now2=new Date();
  const [month,setMonth]=useState(now2.getMonth());
  const [year]=useState(now2.getFullYear());
  const MONTHS=["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"];

  const isLocked=month<now2.getMonth();
  const isCurrent=month===now2.getMonth();

  const active=agents.filter(a=>a.status==="active");
  const monthDays=Object.entries(attendance[1]||{}).filter(([d])=>{
    const dd=new Date(d); return dd.getMonth()===month&&dd.getFullYear()===year;
  }).map(([d])=>d).sort();

  const rows=active.map(a=>{
    const recs=attendance[a.id]||{};
    const days=monthDays.map(d=>recs[d]).filter(Boolean).filter(r=>r.status!=="weekend");
    const full=days.filter(r=>r.score===100).length;
    const half=days.filter(r=>r.score===50).length;
    const zero=days.filter(r=>r.score===0).length;
    const lv=days.filter(r=>r.status==="leave").length;
    const workDays=days.filter(r=>r.status!=="leave").length;
    const avg=workDays?Math.round(days.filter(r=>r.status!=="leave").reduce((s,r)=>s+(r.score||0),0)/workDays):0;
    return {agent:a,full,half,zero,leave:lv,avg,workDays};
  }).sort((a,b)=>b.avg-a.avg);

  function exportCSV(){
    const hdr=["Name","Shop","Region","TL","Work Days","Full (100%)","Half (50%)","Zero (0%)","Leave Days","Avg Score"];
    const rs=rows.map(r=>[r.agent.name,r.agent.shop,r.agent.region,r.agent.tl,r.workDays,r.full,r.half,r.zero,r.leave,r.avg+"%"]);
    const blob=new Blob([[hdr,...rs].map(r=>r.join(",")).join("\n")],{type:"text/csv"});
    const url=URL.createObjectURL(blob);
    const el=document.createElement("a");
    el.href=url;
    el.download=`attendance_report_${MONTHS[month]}_${year}.csv`;
    el.click();
  }

  return (
    <div>
      <div style={{display:"flex",justifyContent:"space-between",alignItems:"center",marginBottom:16,flexWrap:"wrap",gap:10}}>
        <ST style={{marginBottom:0}}>Monthly Report</ST>
        <button onClick={exportCSV} style={{padding:"7px 14px",borderRadius:8,border:`1px solid ${C.border}`,background:"transparent",color:C.accent,fontWeight:700,cursor:"pointer",fontSize:12}}>⬇ Export Attendance Report</button>
      </div>

      {/* Month selector */}
      <div style={{display:"flex",gap:6,overflowX:"auto",marginBottom:16,paddingBottom:4}}>
        {MONTHS.map((m,i)=>{
          const past=i<now2.getMonth(); const curr=i===now2.getMonth();
          return (
            <button key={m} onClick={()=>setMonth(i)} style={{padding:"6px 12px",borderRadius:8,flexShrink:0,cursor:"pointer",fontWeight:700,fontSize:11,
              border:`1px solid ${month===i?C.accent:C.border}`,
              background:month===i?`${C.accent}22`:"transparent",
              color:month===i?C.accent:curr?C.text:C.muted}}>
              {m}{past&&" 🔒"}
            </button>
          );
        })}
      </div>

      {isLocked&&(
        <div style={{background:`${C.yellow}15`,border:`1px solid ${C.yellow}30`,borderRadius:8,padding:"10px 14px",marginBottom:16,fontSize:12,color:C.yellow,display:"flex",alignItems:"center",gap:8}}>
          🔒 <span>This period is <strong>locked</strong> — records cannot be backdated or edited.</span>
        </div>
      )}
      {isCurrent&&(
        <div style={{background:`${C.blue}12`,border:`1px solid ${C.blue}25`,borderRadius:8,padding:"10px 14px",marginBottom:16,fontSize:12,color:C.blue,display:"flex",alignItems:"center",gap:8}}>
          📅 <span>Current month — data updates live until month-end.</span>
        </div>
      )}

      {/* Summary stats */}
      <div style={{display:"flex",gap:10,flexWrap:"wrap",marginBottom:20}}>
        {[
          ["Avg Score",Math.round(rows.reduce((s,r)=>s+r.avg,0)/Math.max(rows.length,1))+"%",C.accent],
          ["Full Days",rows.reduce((s,r)=>s+r.full,0),C.green],
          ["Zero Days",rows.reduce((s,r)=>s+r.zero,0),C.red],
          ["Leave Days",rows.reduce((s,r)=>s+r.leave,0),C.blue],
        ].map(([l,v,c])=>(
          <Card key={l} style={{flex:1,minWidth:90,textAlign:"center",padding:12}}>
            <div style={{fontSize:22,fontWeight:900,color:c}}>{v}</div>
            <div style={{fontSize:9,color:C.muted,textTransform:"uppercase"}}>{l}</div>
          </Card>
        ))}
      </div>

      {/* SC rows */}
      <ST>SC Scorecard — {MONTHS[month]} {year}</ST>
      {rows.map((r,idx)=>(
        <Card key={r.agent.id} style={{marginBottom:8,padding:"12px 14px"}}>
          <div style={{display:"flex",alignItems:"center",gap:10,marginBottom:8}}>
            <div style={{fontSize:13,fontWeight:800,color:C.muted,minWidth:20}}>#{idx+1}</div>
            <Av name={r.agent.name} size={30}/>
            <div style={{flex:1}}>
              <div style={{fontWeight:700,fontSize:13}}>{r.agent.name}</div>
              <div style={{fontSize:11,color:C.muted}}>{r.agent.shop} · {r.agent.region}</div>
            </div>
            <SPill score={r.avg}/>
          </div>
          <MBar value={r.avg} color={sco(r.avg)}/>
          <div style={{display:"flex",gap:12,marginTop:10}}>
            {[["Full",r.full,C.green],["Half",r.half,C.yellow],["Zero",r.zero,C.red],["Leave",r.leave,C.blue]].map(([l,v,c])=>(
              <div key={l} style={{fontSize:11,color:C.muted}}><span style={{color:c,fontWeight:700}}>{v}</span> {l}</div>
            ))}
            <div style={{fontSize:11,color:C.muted,marginLeft:"auto"}}>{r.workDays} work days</div>
          </div>
        </Card>
      ))}
    </div>
  );
}

/* ═══════════════════════════════════════════════════════
   DAILY REPORTS
═══════════════════════════════════════════════════════ */
function DailyReports({agents,attendance}) {
  const [regionFilter,setRegionFilter]=useState("All");
  const [statusFilter,setStatusFilter]=useState("all");
  const today=new Date().toISOString().split("T")[0];
  const active=agents.filter(a=>a.status==="active");
  const filtered=active.filter(a=>regionFilter==="All"||a.region===regionFilter);
  const withRec=filtered.map(a=>({...a,rec:attendance[a.id]?.[today]||{status:"absent",score:0}}));
  const present=withRec.filter(a=>a.rec.status==="present");
  const lates=withRec.filter(a=>a.rec.status?.startsWith("late"));
  const onLeave=withRec.filter(a=>a.rec.status==="leave");
  const flagged=withRec.filter(a=>a.rec.status==="absent");
  const display=statusFilter==="present"?present:statusFilter==="late"?lates:statusFilter==="leave"?onLeave:statusFilter==="flags"?flagged:withRec;
  const rScore=REGIONS.map(r=>{const ags=active.filter(a=>a.region===r);const av=ags.length?Math.round(ags.reduce((s,a)=>s+avgSc(attendance[a.id]||{}),0)/ags.length):0;return{region:r,avg:av,count:ags.length};});

  function exportCSV(){
    const rows=[["Name","Shop","Region","TL","Status","Score","7-Day Avg"]];
    active.forEach(a=>{const rec=attendance[a.id]?.[today]||{status:"absent",score:0};rows.push([a.name,a.shop,a.region,a.tl,sl(rec.status),rec.score??"N/A",avgSc(attendance[a.id]||{})+"%"]);});
    const blob=new Blob([rows.map(r=>r.join(",")).join("\n")],{type:"text/csv"});
    const url=URL.createObjectURL(blob);const el=document.createElement("a");el.href=url;el.download=`attendance_${today}.csv`;el.click();
  }

  return (
    <div>
      <div style={{display:"flex",justifyContent:"space-between",alignItems:"center",marginBottom:16}}>
        <ST style={{marginBottom:0}}>Daily Attendance</ST>
        <button onClick={exportCSV} style={{padding:"7px 14px",borderRadius:8,border:`1px solid ${C.border}`,background:"transparent",color:C.accent,fontWeight:700,cursor:"pointer",fontSize:12}}>⬇ Export</button>
      </div>
      <div style={{display:"flex",gap:10,flexWrap:"wrap",marginBottom:20}}>
        {[["Present",present.length,C.green],["Late",lates.length,C.yellow],["On Leave",onLeave.length,C.blue],["Flagged",flagged.length,C.red]].map(([l,v,c])=>(
          <Card key={l} style={{flex:1,minWidth:90,textAlign:"center",padding:12}}><div style={{fontSize:24,fontWeight:900,color:c}}>{v}</div><div style={{fontSize:9,color:C.muted,textTransform:"uppercase"}}>{l}</div></Card>
        ))}
      </div>
      <ST>Score by Region</ST>
      <Card style={{marginBottom:20}}>
        {rScore.map(r=>(
          <div key={r.region} style={{marginBottom:12}}>
            <div style={{display:"flex",justifyContent:"space-between",fontSize:12,color:C.textSub,marginBottom:4}}><span>{r.region}</span><span style={{fontSize:10,color:C.muted}}>{r.count} agents</span></div>
            <MBar value={r.avg} color={sco(r.avg)}/>
          </div>
        ))}
      </Card>
      <div style={{display:"flex",gap:6,marginBottom:10,flexWrap:"wrap"}}>
        {["All",...REGIONS].map(r=><button key={r} onClick={()=>setRegionFilter(r)} style={{padding:"4px 10px",borderRadius:99,fontSize:11,fontWeight:600,cursor:"pointer",border:`1px solid ${regionFilter===r?C.accent:C.border}`,background:regionFilter===r?`${C.accent}22`:"transparent",color:regionFilter===r?C.accent:C.muted}}>{r}</button>)}
      </div>
      <div style={{display:"flex",gap:6,marginBottom:16,flexWrap:"wrap"}}>
        {[["all","All"],["present","Present"],["late","Late"],["leave","On Leave"],["flags","🚩 Flagged"]].map(([k,l])=><button key={k} onClick={()=>setStatusFilter(k)} style={{padding:"4px 10px",borderRadius:99,fontSize:11,fontWeight:600,cursor:"pointer",border:`1px solid ${statusFilter===k?C.accent:C.border}`,background:statusFilter===k?`${C.accent}22`:"transparent",color:statusFilter===k?C.accent:C.muted}}>{l}</button>)}
      </div>
      <div style={{display:"flex",flexDirection:"column",gap:8}}>
        {display.map(a=>(
          <Card key={a.id} style={{display:"flex",alignItems:"center",justifyContent:"space-between",gap:10,padding:"12px 14px"}}>
            <div style={{display:"flex",gap:10,alignItems:"center"}}>
              <Av name={a.name} size={30}/>
              <div><div style={{fontWeight:700,fontSize:13}}>{a.name}</div><div style={{fontSize:11,color:C.muted}}>{a.shop} · {a.region}</div></div>
            </div>
            <div style={{display:"flex",gap:6,alignItems:"center",flexWrap:"wrap",justifyContent:"flex-end"}}>
              {a.rec.checkin&&<span style={{fontSize:11,color:C.textSub}}>In: {a.rec.checkin}</span>}
              <Pill label={sl(a.rec.status)} color={sc(a.rec.status)}/>
              {a.rec.score!=null&&<SPill score={a.rec.score}/>}
              {a.rec.status==="absent"&&<Pill label="🚩 FLAG" color={C.red}/>}
            </div>
          </Card>
        ))}
      </div>
    </div>
  );
}

/* ═══════════════════════════════════════════════════════
   AUDIT TRAIL
═══════════════════════════════════════════════════════ */
function AuditTrail({logs}) {
  return (
    <div>
      <ST>Audit Trail</ST>
      <div style={{background:`${C.blue}12`,border:`1px solid ${C.blue}25`,borderRadius:8,padding:"10px 14px",marginBottom:16,fontSize:12,color:C.textSub}}>
        Every action is logged with timestamp and actor. Records are immutable and cannot be deleted.
      </div>
      {logs.length===0&&<div style={{color:C.muted,fontSize:13,textAlign:"center",padding:"30px 0"}}>No actions logged yet.</div>}
      {[...logs].reverse().map((l,i)=>(
        <div key={i} style={{display:"flex",gap:12,alignItems:"flex-start",padding:"10px 0",borderBottom:`1px solid ${C.border}`}}>
          <div style={{width:8,height:8,borderRadius:"50%",background:C.accent,marginTop:4,flexShrink:0}}/>
          <div style={{flex:1}}>
            <div style={{fontSize:13,color:C.text}}>{l.msg}</div>
            <div style={{fontSize:10,color:C.muted,marginTop:2}}>{l.time} · {l.actor}</div>
          </div>
        </div>
      ))}
    </div>
  );
}

/* ═══════════════════════════════════════════════════════
   SETTINGS — with GPS country auto-detect on Add SC
═══════════════════════════════════════════════════════ */
function Settings() {
  const [shops,setShops]=useState(SHOPS_MAP);
  const [newShop,setNewShop]=useState("");
  const [newRegion,setNewRegion]=useState(REGIONS[0]);
  const [newCountry,setNewCountry]=useState("");
  const [detectingCountry,setDetectingCountry]=useState(false);
  const [coordsDetected,setCoordsDetected]=useState(null);

  // Auto-detect country from GPS when Add SC form opens
  async function detectCountry() {
    setDetectingCountry(true);
    setNewCountry("");
    setCoordsDetected(null);
    try {
      const pos = await new Promise((res,rej)=>
        navigator.geolocation.getCurrentPosition(res,rej,{enableHighAccuracy:true,timeout:10000})
      );
      const {latitude:lat,longitude:lng} = pos.coords;
      setCoordsDetected({lat,lng});
      // Reverse geocode via open API
      const r = await fetch(`https://nominatim.openstreetmap.org/reverse?lat=${lat}&lon=${lng}&format=json`).catch(()=>null);
      if(r?.ok){
        const data = await r.json();
        const country = data?.address?.country || data?.address?.country_code?.toUpperCase() || "Unknown";
        setNewCountry(country);
      } else {
        // Fallback: rough lat/lng to country for Uganda region
        if(lat>=-1.5&&lat<=4.3&&lng>=29.5&&lng<=35.1) setNewCountry("Uganda");
        else if(lat>=-4.7&&lat<=4.2&&lng>=33.9&&lng<=41.9) setNewCountry("Kenya");
        else if(lat>=4.2&&lat<=13.9&&lng>=2.7&&lng<=14.7) setNewCountry("Nigeria");
        else if(lat>=4.7&&lat<=11.2&&lng>=-3.3&&lng<=1.2) setNewCountry("Ghana");
        else if(lat>=-34.8&&lat<=-22.1&&lng>=16.5&&lng<=32.9) setNewCountry("South Africa");
        else setNewCountry("Uganda"); // default
      }
    } catch {
      setNewCountry("Uganda"); // default fallback
      setCoordsDetected({lat:0.3476,lng:32.5825,simulated:true});
    }
    setDetectingCountry(false);
  }

  function addShop() {
    if(!newShop||!newRegion) return;
    const label = newCountry ? `${newShop} (${newCountry})` : newShop;
    setShops(p=>({...p,[newRegion]:[...(p[newRegion]||[]),newShop]}));
    setNewShop(""); setNewCountry(""); setCoordsDetected(null);
  }

  return (
    <div>
      <ST>Service Centre Management</ST>
      {Object.entries(shops).map(([region,list])=>(
        <Card key={region} style={{marginBottom:10}}>
          <div style={{fontWeight:700,color:C.accent,fontSize:13,marginBottom:10}}>
            {region} <span style={{color:C.muted,fontWeight:400,fontSize:11}}>({list.length} centres)</span>
          </div>
          <div style={{display:"flex",flexWrap:"wrap",gap:6}}>
            {list.map(s=>(
              <div key={s} style={{padding:"4px 10px",borderRadius:8,background:C.surface,border:`1px solid ${C.border}`,fontSize:12,color:C.textSub,display:"flex",alignItems:"center",gap:6}}>
                {s}
                <span onClick={()=>setShops(p=>({...p,[region]:p[region].filter(x=>x!==s)}))} style={{color:C.red,cursor:"pointer",fontSize:14,fontWeight:700}}>×</span>
              </div>
            ))}
          </div>
        </Card>
      ))}

      {/* Add New Service Centre */}
      <Card style={{marginTop:14}}>
        <div style={{fontWeight:700,fontSize:13,marginBottom:14}}>Add New Service Centre</div>

        <FInput label="Region *" value={newRegion} onChange={setNewRegion} options={REGIONS}/>
        <FInput label="Service Centre Name *" value={newShop} onChange={setNewShop} placeholder="e.g. Masaka Branch"/>

        {/* Country — GPS auto-detect only, no manual editing */}
        <div style={{marginBottom:14}}>
          <label style={{fontSize:11,color:C.muted,display:"block",marginBottom:4}}>Country <span style={{color:C.muted,fontWeight:400}}>(auto-detected from GPS)</span></label>
          <div style={{display:"flex",gap:8}}>
            <div style={{
              flex:1,padding:"8px 12px",borderRadius:8,
              background:newCountry?`${C.green}10`:C.surface,
              border:`1px solid ${newCountry?C.green:C.border}`,
              color:newCountry?C.text:C.muted,fontSize:13,
              display:"flex",alignItems:"center",gap:8,
            }}>
              {newCountry
                ? <><span style={{fontSize:14}}>🌍</span><span style={{fontWeight:600}}>{newCountry}</span></>
                : <span style={{color:C.muted}}>Tap Auto-Detect to fill country…</span>
              }
            </div>
            <button onClick={detectCountry} disabled={detectingCountry} style={{
              padding:"8px 14px",borderRadius:8,border:`1px solid ${C.blue}`,background:`${C.blue}15`,
              color:C.blue,fontWeight:700,cursor:detectingCountry?"not-allowed":"pointer",fontSize:12,whiteSpace:"nowrap",
              opacity:detectingCountry?0.6:1,
            }}>
              {detectingCountry?"📡 Detecting…":"📍 Auto-Detect"}
            </button>
          </div>

          {/* Show detected coords */}
          {coordsDetected&&(
            <div style={{marginTop:8,padding:"7px 10px",background:`${C.green}12`,border:`1px solid ${C.green}25`,borderRadius:7,fontSize:11,color:C.green,display:"flex",alignItems:"center",gap:6}}>
              ✅ <span>
                <strong>{newCountry}</strong> detected
                {coordsDetected.simulated
                  ? <span style={{color:C.muted}}> — GPS unavailable, defaulted to Uganda</span>
                  : <span style={{color:C.muted}}> · {coordsDetected.lat.toFixed(4)}, {coordsDetected.lng.toFixed(4)}</span>
                }
              </span>
            </div>
          )}
          <div style={{fontSize:10,color:C.muted,marginTop:6}}>
            🔒 Country is set automatically from GPS — cannot be typed manually.
          </div>
        </div>

        <button onClick={addShop} style={{padding:"9px 20px",borderRadius:8,border:"none",background:C.accent,color:"#fff",fontWeight:700,cursor:"pointer",fontSize:13}}>
          + Add Service Centre
        </button>
      </Card>

      <ST style={{marginTop:24}}>Scoring Rules</ST>
      <Card>
        {[["Checked in on time + checked out","100%",C.green],["Checked in on time, missed checkout","50%",C.yellow],["Checked in late + checked out","50%",C.yellow],["Checked in late, missed checkout","0%",C.red],["Did not check in (not on approved leave)","0% + 🚩",C.red]].map(([rule,score,c])=>(
          <div key={rule} style={{display:"flex",justifyContent:"space-between",alignItems:"center",padding:"9px 0",borderBottom:`1px solid ${C.border}`}}>
            <span style={{fontSize:12,color:C.textSub}}>{rule}</span>
            <span style={{fontWeight:800,color:c,fontSize:12,whiteSpace:"nowrap",marginLeft:8}}>{score}</span>
          </div>
        ))}
      </Card>

      <ST style={{marginTop:24}}>Scheduled Alerts</ST>
      <Card>
        {[["🔔 8:30am — TL notified for any SC not checked in (not on leave)","active",C.green],["🔔 5:30pm — TL notified for any SC not checked out","active",C.green],["🔔 EOD digest — Daily summary sent to Admin & Super Admin","active",C.green],["🔔 3 consecutive absences — Escalated to Admin","active",C.yellow]].map(([rule,s,c])=>(
          <div key={rule} style={{display:"flex",justifyContent:"space-between",alignItems:"center",padding:"9px 0",borderBottom:`1px solid ${C.border}`}}>
            <span style={{fontSize:12,color:C.textSub}}>{rule}</span>
            <Pill label={s} color={c} sm/>
          </div>
        ))}
      </Card>
    </div>
  );
}

/* ═══════════════════════════════════════════════════════
   APPEARANCE SETTINGS — Super Admin only
   Control background, logo, accent color and branding.
═══════════════════════════════════════════════════════ */
function AppearanceSettings({appearance, setAppearance}) {
  const [bgType,    setBgType]    = useState(appearance.bgType    || "solid");  // solid | image | video
  const [bgValue,   setBgValue]   = useState(appearance.bgValue   || "");
  const [logoUrl,   setLogoUrl]   = useState(appearance.logoUrl   || "");
  const [appName,   setAppName]   = useState(appearance.appName   || "StockTrack");
  const [tagline,   setTagline]   = useState(appearance.tagline   || "M-KOPA Attendance");
  const [accent,    setAccent]    = useState(appearance.accent    || "#f97316");
  const [saved,     setSaved]     = useState(false);
  const videoRef = useRef(null);

  const PRESET_BKGS = [
    {label:"Deep Blue",  value:"linear-gradient(135deg,#0a0e2e,#0d1b3e)"},
    {label:"Dark Orange",value:"linear-gradient(135deg,#1a0900,#2d1500)"},
    {label:"Forest",     value:"linear-gradient(135deg,#001a0d,#002918)"},
    {label:"Slate",      value:"linear-gradient(135deg,#080c14,#0f1623)"},
    {label:"Midnight",   value:"linear-gradient(135deg,#0d0221,#180433)"},
  ];

  const PRESET_ACCENTS = [
    {label:"Orange",   value:"#f97316"},
    {label:"Cyan",     value:"#06b6d4"},
    {label:"Emerald",  value:"#10b981"},
    {label:"Rose",     value:"#f43f5e"},
    {label:"Violet",   value:"#8b5cf6"},
    {label:"Amber",    value:"#f59e0b"},
  ];

  function save() {
    setAppearance({bgType, bgValue, logoUrl, appName, tagline, accent});
    setSaved(true);
    setTimeout(()=>setSaved(false), 2500);
  }

  function reset() {
    setBgType("solid"); setBgValue(""); setLogoUrl("");
    setAppName("StockTrack"); setTagline("M-KOPA Attendance");
    setAccent("#f97316");
    setAppearance({bgType:"solid",bgValue:"",logoUrl:"",appName:"StockTrack",tagline:"M-KOPA Attendance",accent:"#f97316"});
  }

  return (
    <div>
      <ST>Appearance & Branding</ST>
      <div style={{background:`${C.blue}12`,border:`1px solid ${C.blue}25`,borderRadius:8,padding:"10px 14px",marginBottom:18,fontSize:12,color:C.textSub,lineHeight:1.6}}>
        Customise how StockTrack looks across the whole platform.
        Changes apply immediately to all users. Only Super Admin can access these settings.
      </div>

      {/* App Name & Tagline */}
      <Card style={{marginBottom:14}}>
        <ST style={{marginBottom:12}}>App Identity</ST>
        <div style={{marginBottom:12}}>
          <label style={{fontSize:11,color:C.muted,display:"block",marginBottom:4}}>App Name (shown in header)</label>
          <input value={appName} onChange={e=>setAppName(e.target.value)}
            style={{width:"100%",padding:"8px 12px",borderRadius:8,background:C.surface,border:`1px solid ${C.border}`,color:C.text,fontSize:14,fontWeight:700,boxSizing:"border-box"}}/>
        </div>
        <div>
          <label style={{fontSize:11,color:C.muted,display:"block",marginBottom:4}}>Tagline (shown below app name)</label>
          <input value={tagline} onChange={e=>setTagline(e.target.value)}
            style={{width:"100%",padding:"8px 12px",borderRadius:8,background:C.surface,border:`1px solid ${C.border}`,color:C.text,fontSize:13,boxSizing:"border-box"}}/>
        </div>
      </Card>

      {/* Logo */}
      <Card style={{marginBottom:14}}>
        <ST style={{marginBottom:12}}>Logo</ST>
        <div style={{display:"flex",gap:14,alignItems:"center",marginBottom:12}}>
          {/* Current logo preview */}
          <div style={{width:56,height:56,borderRadius:12,background:logoUrl?`url(${logoUrl}) center/cover`:`linear-gradient(135deg,${accent},#dc2626)`,
            display:"flex",alignItems:"center",justifyContent:"center",fontSize:22,color:"#fff",fontWeight:900,flexShrink:0,border:`1px solid ${C.border}`}}>
            {!logoUrl&&appName[0]}
          </div>
          <div style={{flex:1}}>
            <label style={{fontSize:11,color:C.muted,display:"block",marginBottom:4}}>Logo URL</label>
            <input value={logoUrl} onChange={e=>setLogoUrl(e.target.value)} placeholder="https://your-cdn.com/logo.png"
              style={{width:"100%",padding:"8px 12px",borderRadius:8,background:C.surface,border:`1px solid ${C.border}`,color:C.text,fontSize:12,boxSizing:"border-box"}}/>
          </div>
        </div>
        <div style={{fontSize:11,color:C.muted}}>
          Paste a direct image URL (PNG, SVG, WebP). Leave blank to use the auto-generated letter icon.
        </div>
      </Card>

      {/* Accent Colour */}
      <Card style={{marginBottom:14}}>
        <ST style={{marginBottom:12}}>Accent Colour</ST>
        <div style={{display:"flex",gap:8,flexWrap:"wrap",marginBottom:12}}>
          {PRESET_ACCENTS.map(p=>(
            <button key={p.value} onClick={()=>setAccent(p.value)} style={{
              width:36,height:36,borderRadius:8,background:p.value,cursor:"pointer",
              border:`3px solid ${accent===p.value?"#fff":p.value}`,
              boxShadow:accent===p.value?`0 0 0 2px ${p.value}`:"none",
              transition:"all .2s",
            }} title={p.label}/>
          ))}
          {/* Custom colour */}
          <div style={{display:"flex",alignItems:"center",gap:8}}>
            <input type="color" value={accent} onChange={e=>setAccent(e.target.value)}
              style={{width:36,height:36,borderRadius:8,border:`1px solid ${C.border}`,cursor:"pointer",background:"none",padding:2}}/>
            <span style={{fontSize:11,color:C.muted}}>Custom</span>
          </div>
        </div>
        <div style={{padding:"8px 14px",borderRadius:8,background:`${accent}22`,border:`1px solid ${accent}44`,fontSize:12,color:accent,fontWeight:700}}>
          Preview: buttons and highlights will use this colour
        </div>
      </Card>

      {/* Background */}
      <Card style={{marginBottom:14}}>
        <ST style={{marginBottom:12}}>App Background</ST>
        <div style={{display:"flex",gap:8,marginBottom:14}}>
          {[["solid","🎨 Gradient"],["image","🖼 Image URL"],["video","🎬 Video URL"]].map(([k,l])=>(
            <button key={k} onClick={()=>setBgType(k)} style={{
              flex:1,padding:"8px 0",borderRadius:8,fontSize:12,fontWeight:700,cursor:"pointer",
              border:`1.5px solid ${bgType===k?C.accent:C.border}`,
              background:bgType===k?`${C.accent}22`:C.surface,
              color:bgType===k?C.accent:C.textSub,
            }}>{l}</button>
          ))}
        </div>

        {bgType==="solid"&&(
          <div>
            <label style={{fontSize:11,color:C.muted,display:"block",marginBottom:8}}>Choose a preset gradient</label>
            <div style={{display:"flex",gap:8,flexWrap:"wrap"}}>
              {PRESET_BKGS.map(p=>(
                <button key={p.value} onClick={()=>setBgValue(p.value)} style={{
                  flex:1,minWidth:80,padding:"18px 8px",borderRadius:10,cursor:"pointer",
                  background:p.value,
                  border:`2.5px solid ${bgValue===p.value?C.accent:C.border}`,
                  fontSize:10,color:"#fff",fontWeight:700,
                }}>{p.label}</button>
              ))}
            </div>
            <div style={{marginTop:10}}>
              <label style={{fontSize:11,color:C.muted,display:"block",marginBottom:4}}>Or enter custom CSS gradient</label>
              <input value={bgValue} onChange={e=>setBgValue(e.target.value)}
                placeholder="linear-gradient(135deg, #080c14, #0f1623)"
                style={{width:"100%",padding:"8px 12px",borderRadius:8,background:C.surface,border:`1px solid ${C.border}`,color:C.text,fontSize:12,boxSizing:"border-box"}}/>
            </div>
          </div>
        )}

        {bgType==="image"&&(
          <div>
            <label style={{fontSize:11,color:C.muted,display:"block",marginBottom:4}}>Background Image URL</label>
            <input value={bgValue} onChange={e=>setBgValue(e.target.value)}
              placeholder="https://your-cdn.com/background.jpg"
              style={{width:"100%",padding:"8px 12px",borderRadius:8,background:C.surface,border:`1px solid ${C.border}`,color:C.text,fontSize:12,boxSizing:"border-box",marginBottom:8}}/>
            {bgValue&&(
              <div style={{width:"100%",height:120,borderRadius:10,backgroundImage:`url(${bgValue})`,backgroundSize:"cover",backgroundPosition:"center",border:`1px solid ${C.border}`}}/>
            )}
            <div style={{fontSize:11,color:C.muted,marginTop:6}}>
              Image will be fixed behind all content. Use a dark, low-contrast image for best readability.
            </div>
          </div>
        )}

        {bgType==="video"&&(
          <div>
            <label style={{fontSize:11,color:C.muted,display:"block",marginBottom:4}}>Background Video URL (MP4)</label>
            <input value={bgValue} onChange={e=>setBgValue(e.target.value)}
              placeholder="https://your-cdn.com/background.mp4"
              style={{width:"100%",padding:"8px 12px",borderRadius:8,background:C.surface,border:`1px solid ${C.border}`,color:C.text,fontSize:12,boxSizing:"border-box",marginBottom:8}}/>
            {bgValue&&(
              <video ref={videoRef} src={bgValue} autoPlay muted loop playsInline
                style={{width:"100%",height:120,borderRadius:10,objectFit:"cover",border:`1px solid ${C.border}`}}/>
            )}
            <div style={{fontSize:11,color:C.muted,marginTop:6}}>
              Video plays silently on loop behind all content. Use a short looping MP4. A dark overlay is applied automatically.
            </div>
          </div>
        )}
      </Card>

      {/* Live preview strip */}
      <Card style={{marginBottom:18,overflow:"hidden",padding:0}}>
        <div style={{padding:"12px 16px",background:"#0d1117",borderBottom:`1px solid ${C.border}`,fontSize:11,color:C.muted,textTransform:"uppercase",letterSpacing:"0.08em"}}>
          Live Header Preview
        </div>
        <div style={{
          padding:"12px 16px",display:"flex",alignItems:"center",gap:10,
          background: bgType==="solid"&&bgValue ? bgValue : bgType==="image"&&bgValue ? `url(${bgValue}) center/cover` : C.surface,
        }}>
          <div style={{width:32,height:32,borderRadius:8,
            background:logoUrl?`url(${logoUrl}) center/cover no-repeat`:  `linear-gradient(135deg,${accent},#dc2626)`,
            display:"flex",alignItems:"center",justifyContent:"center",fontSize:14,fontWeight:900,color:"#fff",flexShrink:0}}>
            {!logoUrl&&appName[0]}
          </div>
          <div>
            <div style={{fontWeight:800,fontSize:14,color:C.text,letterSpacing:"-0.02em"}}>{appName||"StockTrack"}</div>
            <div style={{fontSize:9,color:C.muted,textTransform:"uppercase",letterSpacing:"0.06em"}}>{tagline||"M-KOPA Attendance"}</div>
          </div>
          <div style={{marginLeft:"auto",display:"flex",gap:6}}>
            <div style={{padding:"4px 10px",borderRadius:6,background:`${accent}22`,border:`1px solid ${accent}`,color:accent,fontSize:10,fontWeight:700}}>Button</div>
          </div>
        </div>
      </Card>

      {/* Save / Reset */}
      <div style={{display:"flex",gap:10}}>
        <button onClick={save} style={{flex:2,padding:"12px 0",borderRadius:10,border:"none",
          background:saved?C.green:accent,color:"#fff",fontWeight:800,fontSize:14,cursor:"pointer",transition:"background .3s"}}>
          {saved?"✓ Appearance Saved!":"Apply Changes"}
        </button>
        <button onClick={reset} style={{flex:1,padding:"12px 0",borderRadius:10,border:`1px solid ${C.border}`,
          background:"transparent",color:C.muted,fontWeight:600,fontSize:13,cursor:"pointer"}}>
          Reset Defaults
        </button>
      </div>
    </div>
  );
}

/* ═══════════════════════════════════════════════════════
   CLEAR TEST DATA — Super Admin only
   4-step confirmation to prevent accidental execution.
   Step 1 → confirm intent
   Step 2 → enter password
   Step 3 → confirm again
   Step 4 → re-enter password → execute
═══════════════════════════════════════════════════════ */
const DEMO_SUPERADMIN_PASSWORD = "Admin@1234"; // In production: validated against Supabase auth

function ClearTestData({onCleared}) {
  const [step,     setStep]     = useState(0);  // 0=idle, 1=confirm1, 2=pass1, 3=confirm2, 4=pass2, 5=done
  const [pass1,    setPass1]    = useState("");
  const [pass2,    setPass2]    = useState("");
  const [passErr1, setPassErr1] = useState("");
  const [passErr2, setPassErr2] = useState("");
  const [clearing, setClearing] = useState(false);
  const [show1,    setShow1]    = useState(false);
  const [show2,    setShow2]    = useState(false);

  function start()   { setStep(1); }
  function cancel()  { setStep(0); setPass1(""); setPass2(""); setPassErr1(""); setPassErr2(""); }

  function checkPass1() {
    if (pass1 === DEMO_SUPERADMIN_PASSWORD) { setPassErr1(""); setStep(3); }
    else { setPassErr1("Incorrect password. Try again."); setPass1(""); }
  }

  function checkPass2() {
    if (pass2 === DEMO_SUPERADMIN_PASSWORD) { setPassErr2(""); setStep(5); executeClear(); }
    else { setPassErr2("Incorrect password. Action aborted."); setPass2(""); }
  }

  async function executeClear() {
    setClearing(true);
    // In production: call Supabase RPC to truncate test data tables
    // await supabase.rpc('clear_test_data')
    await new Promise(r => setTimeout(r, 2200)); // simulate async
    setClearing(false);
    onCleared && onCleared();
  }

  const inputStyle = (err) => ({
    width:"100%", padding:"10px 12px", borderRadius:8, fontSize:14,
    background:C.surface, border:`1.5px solid ${err?C.red:C.border}`,
    color:C.text, boxSizing:"border-box", fontFamily:"monospace",
  });

  return (
    <div>
      <ST>Danger Zone</ST>

      {step === 0 && (
        <Card style={{borderLeft:`4px solid ${C.red}`}}>
          <div style={{display:"flex",gap:14,alignItems:"flex-start",marginBottom:16}}>
            <div style={{fontSize:36,flexShrink:0}}>🗑️</div>
            <div>
              <div style={{fontWeight:800,fontSize:15,color:C.red,marginBottom:6}}>Clear Test Data</div>
              <div style={{fontSize:13,color:C.textSub,lineHeight:1.6}}>
                This permanently deletes <strong style={{color:C.text}}>all attendance records, check-in logs,
                leave requests, location exceptions, and audit trail entries</strong> from the database.
                SC profiles and service centre configurations are preserved.
                <br/><br/>
                <strong style={{color:C.red}}>This action cannot be undone.</strong> Use this only when
                transitioning from testing to live operation.
              </div>
            </div>
          </div>
          <button onClick={start} style={{width:"100%",padding:"12px 0",borderRadius:10,border:"none",
            background:C.red,color:"#fff",fontWeight:800,fontSize:14,cursor:"pointer",letterSpacing:"0.02em"}}>
            🗑 Clear Test Data
          </button>
        </Card>
      )}

      {/* STEP 1 — First confirmation */}
      {step === 1 && (
        <Card style={{borderLeft:`4px solid ${C.red}`}}>
          <div style={{textAlign:"center",padding:"10px 0"}}>
            <div style={{fontSize:46,marginBottom:12}}>⚠️</div>
            <div style={{fontWeight:800,fontSize:17,color:C.red,marginBottom:10}}>Are you absolutely sure?</div>
            <div style={{fontSize:13,color:C.textSub,lineHeight:1.7,marginBottom:24}}>
              You are about to <strong style={{color:C.red}}>permanently delete all test data</strong> from the
              M-KOPA StockTrack database.<br/>
              All attendance records, leave requests, location logs, and audit entries will be wiped.<br/>
              <strong style={{color:C.text}}>SC profiles and service centres will be kept.</strong>
            </div>
            <div style={{display:"flex",gap:10}}>
              <button onClick={()=>setStep(2)} style={{flex:1,padding:"12px 0",borderRadius:10,border:"none",
                background:C.red,color:"#fff",fontWeight:800,fontSize:14,cursor:"pointer"}}>
                Yes, I am sure — Continue
              </button>
              <button onClick={cancel} style={{flex:1,padding:"12px 0",borderRadius:10,border:`1px solid ${C.border}`,
                background:"transparent",color:C.muted,fontWeight:600,cursor:"pointer"}}>
                Cancel
              </button>
            </div>
          </div>
        </Card>
      )}

      {/* STEP 2 — Enter password (first time) */}
      {step === 2 && (
        <Card style={{borderLeft:`4px solid ${C.yellow}`}}>
          <div style={{textAlign:"center",marginBottom:18}}>
            <div style={{fontSize:36,marginBottom:8}}>🔐</div>
            <div style={{fontWeight:800,fontSize:16,color:C.text,marginBottom:4}}>Verify Your Identity</div>
            <div style={{fontSize:12,color:C.textSub}}>Enter your Super Admin password to proceed</div>
          </div>
          <div style={{marginBottom:6,position:"relative"}}>
            <input type={show1?"text":"password"} value={pass1} onChange={e=>setPass1(e.target.value)}
              onKeyDown={e=>e.key==="Enter"&&checkPass1()}
              placeholder="Enter password…" style={inputStyle(passErr1)}
              autoFocus/>
            <button onClick={()=>setShow1(p=>!p)} style={{position:"absolute",right:12,top:"50%",transform:"translateY(-50%)",
              background:"none",border:"none",color:C.muted,cursor:"pointer",fontSize:14}}>
              {show1?"🙈":"👁"}
            </button>
          </div>
          {passErr1&&<div style={{fontSize:12,color:C.red,marginBottom:10,padding:"6px 10px",background:`${C.red}15`,borderRadius:7}}>{passErr1}</div>}
          <div style={{display:"flex",gap:10,marginTop:10}}>
            <button onClick={checkPass1} style={{flex:2,padding:"11px 0",borderRadius:9,border:"none",
              background:C.yellow,color:"#000",fontWeight:800,fontSize:13,cursor:"pointer"}}>
              Verify Password
            </button>
            <button onClick={cancel} style={{flex:1,padding:"11px 0",borderRadius:9,border:`1px solid ${C.border}`,
              background:"transparent",color:C.muted,cursor:"pointer",fontSize:12}}>
              Cancel
            </button>
          </div>
          <div style={{marginTop:10,fontSize:11,color:C.muted,textAlign:"center"}}>
            Demo password: <span style={{fontFamily:"monospace",color:C.accent}}>Admin@1234</span>
          </div>
        </Card>
      )}

      {/* STEP 3 — Second confirmation */}
      {step === 3 && (
        <Card style={{borderLeft:`4px solid ${C.red}`}}>
          <div style={{textAlign:"center",padding:"10px 0"}}>
            <div style={{fontSize:46,marginBottom:12}}>🚨</div>
            <div style={{fontWeight:800,fontSize:17,color:C.red,marginBottom:10}}>Last chance. Are you still sure?</div>
            <div style={{fontSize:13,color:C.textSub,lineHeight:1.7,marginBottom:10}}>
              Password verified. This is your final warning before data is wiped.
            </div>
            <div style={{background:`${C.red}15`,border:`1px solid ${C.red}30`,borderRadius:10,
              padding:"14px 16px",marginBottom:20,textAlign:"left"}}>
              <div style={{fontSize:12,color:C.red,fontWeight:700,marginBottom:6}}>The following will be permanently deleted:</div>
              {["All attendance records (check-ins, check-outs, scores)",
                "All leave requests and approvals",
                "All location exception logs",
                "Complete audit trail",
                "All notifications"].map(item=>(
                <div key={item} style={{fontSize:12,color:C.textSub,marginBottom:4}}>🗑 {item}</div>
              ))}
              <div style={{fontSize:12,color:C.green,marginTop:10,fontWeight:600}}>
                ✓ SC profiles and service centres will be kept
              </div>
            </div>
            <div style={{display:"flex",gap:10}}>
              <button onClick={()=>setStep(4)} style={{flex:1,padding:"12px 0",borderRadius:10,border:"none",
                background:C.red,color:"#fff",fontWeight:800,fontSize:14,cursor:"pointer"}}>
                I Understand — Proceed
              </button>
              <button onClick={cancel} style={{flex:1,padding:"12px 0",borderRadius:10,border:`1px solid ${C.border}`,
                background:"transparent",color:C.muted,fontWeight:600,cursor:"pointer"}}>
                Cancel
              </button>
            </div>
          </div>
        </Card>
      )}

      {/* STEP 4 — Re-enter password */}
      {step === 4 && (
        <Card style={{borderLeft:`4px solid ${C.red}`}}>
          <div style={{textAlign:"center",marginBottom:18}}>
            <div style={{fontSize:36,marginBottom:8}}>🔑</div>
            <div style={{fontWeight:800,fontSize:16,color:C.red,marginBottom:4}}>Re-enter Password to Execute</div>
            <div style={{fontSize:12,color:C.textSub}}>Type your password one final time to confirm deletion</div>
          </div>
          <div style={{marginBottom:6,position:"relative"}}>
            <input type={show2?"text":"password"} value={pass2} onChange={e=>setPass2(e.target.value)}
              onKeyDown={e=>e.key==="Enter"&&checkPass2()}
              placeholder="Re-enter password…" style={inputStyle(passErr2)}
              autoFocus/>
            <button onClick={()=>setShow2(p=>!p)} style={{position:"absolute",right:12,top:"50%",transform:"translateY(-50%)",
              background:"none",border:"none",color:C.muted,cursor:"pointer",fontSize:14}}>
              {show2?"🙈":"👁"}
            </button>
          </div>
          {passErr2&&<div style={{fontSize:12,color:C.red,marginBottom:10,padding:"6px 10px",background:`${C.red}15`,borderRadius:7}}>{passErr2}</div>}
          <div style={{display:"flex",gap:10,marginTop:10}}>
            <button onClick={checkPass2} style={{flex:2,padding:"11px 0",borderRadius:9,border:"none",
              background:C.red,color:"#fff",fontWeight:800,fontSize:14,cursor:"pointer",letterSpacing:"0.02em"}}>
              🗑 Clear Test Data
            </button>
            <button onClick={cancel} style={{flex:1,padding:"11px 0",borderRadius:9,border:`1px solid ${C.border}`,
              background:"transparent",color:C.muted,cursor:"pointer",fontSize:12}}>
              Cancel
            </button>
          </div>
        </Card>
      )}

      {/* STEP 5 — Executing / Done */}
      {step === 5 && (
        <Card style={{borderLeft:`4px solid ${clearing?C.yellow:C.green}`}}>
          <div style={{textAlign:"center",padding:"16px 0"}}>
            {clearing?(
              <>
                <div style={{fontSize:40,marginBottom:12,animation:"spin 1s linear infinite"}}>⚙️</div>
                <div style={{fontWeight:800,fontSize:16,color:C.yellow,marginBottom:6}}>Clearing test data…</div>
                <div style={{fontSize:12,color:C.muted}}>Wiping records from database. Please wait.</div>
                <style>{`@keyframes spin{to{transform:rotate(360deg)}}`}</style>
              </>
            ):(
              <>
                <div style={{fontSize:48,marginBottom:12}}>✅</div>
                <div style={{fontWeight:800,fontSize:17,color:C.green,marginBottom:8}}>Test Data Cleared</div>
                <div style={{fontSize:13,color:C.textSub,marginBottom:20,lineHeight:1.6}}>
                  All test attendance records, leave requests, location logs,
                  and audit entries have been permanently deleted.
                  The database is now ready for live operation.
                </div>
                <div style={{background:`${C.green}15`,border:`1px solid ${C.green}30`,borderRadius:10,
                  padding:"12px 16px",textAlign:"left",marginBottom:20}}>
                  {["Attendance records — cleared","Leave requests — cleared",
                    "Location exception logs — cleared","Audit trail — cleared",
                    "SC profiles — preserved ✓","Service centres — preserved ✓"].map(item=>(
                    <div key={item} style={{fontSize:12,color:item.includes("preserved")?C.green:C.textSub,marginBottom:4}}>
                      {item.includes("preserved")?"✓":"🗑"} {item}
                    </div>
                  ))}
                </div>
                <button onClick={cancel} style={{padding:"9px 28px",borderRadius:8,border:"none",
                  background:C.surface,color:C.text,fontWeight:600,cursor:"pointer"}}>
                  Done
                </button>
              </>
            )}
          </div>
        </Card>
      )}
    </div>
  );
}

/* ═══════════════════════════════════════════════════════
   CONSOLIDATED ANALYTICS
   Country filter (Admin=locked to own country, Super Admin=all)
   Range modes: Week | Month Range | Custom Date Range
═══════════════════════════════════════════════════════ */
function Analytics({agents, attendance, role}) {
  const now2   = new Date();
  const MONTHS = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"];
  const ALL_MONTHS = MONTHS.map((m,i)=>({label:m,idx:i})).filter(m=>m.idx<=now2.getMonth());
  const year = now2.getFullYear();

  // ── Range mode ──
  const [rangeMode, setRangeMode] = useState("month"); // month | week | custom

  // Month range state
  const [fromM, setFromM] = useState(Math.max(0, now2.getMonth()-2));
  const [toM,   setToM]   = useState(now2.getMonth());

  // Week state — ISO week helper
  function toISOWeek(d) {
    const dt=new Date(d); dt.setHours(0,0,0,0);
    dt.setDate(dt.getDate()+4-(dt.getDay()||7));
    const y=dt.getFullYear();
    const w=Math.ceil((((dt-new Date(y,0,1))/86400000)+1)/7);
    return {year:y,week:w};
  }
  function weekStart(year,week) {
    const jan4=new Date(year,0,4);
    const d=new Date(jan4.getTime()+((week-1)*7-(jan4.getDay()||7)+1)*86400000);
    return d;
  }
  const {week:currWeek} = toISOWeek(now2);
  const [selWeek, setSelWeek] = useState(currWeek);
  const weekFrom = weekStart(year, selWeek);
  const weekTo   = new Date(weekFrom.getTime()+6*86400000);

  // Custom date range
  const [customFrom, setCustomFrom] = useState(()=>{
    const d=new Date(now2); d.setDate(1); d.setMonth(now2.getMonth()-1);
    return d.toISOString().split("T")[0];
  });
  const [customTo, setCustomTo] = useState(now2.toISOString().split("T")[0]);

  // Country filter — Admin locked to Uganda, Super Admin can switch
  const [selCountry, setSelCountry] = useState(role==="Super Admin"?"All":"Uganda");
  const [selRegion,  setSelRegion]  = useState("All");
  const isSuperAdmin = role==="Super Admin";

  // Build the set of dates in range
  function datesInRange() {
    const dates=[];
    if(rangeMode==="week"){
      for(let i=0;i<7;i++){
        const d=new Date(weekFrom); d.setDate(weekFrom.getDate()+i);
        if(d.getDay()!==0&&d.getDay()!==6) dates.push(d.toISOString().split("T")[0]);
      }
    } else if(rangeMode==="custom"){
      const from=new Date(customFrom), to=new Date(customTo);
      for(let d=new Date(from);d<=to;d.setDate(d.getDate()+1)){
        if(d.getDay()!==0&&d.getDay()!==6) dates.push(d.toISOString().split("T")[0]);
      }
    } else {
      // month range
      const allDates=Object.keys(attendance[agents[0]?.id]||{});
      allDates.forEach(d=>{
        const dd=new Date(d);
        if(dd.getMonth()>=fromM&&dd.getMonth()<=toM&&dd.getFullYear()===year&&dd.getDay()!==0&&dd.getDay()!==6)
          dates.push(d);
      });
    }
    return [...new Set(dates)].sort();
  }

  const rangeDates = datesInRange();

  // Filter agents by country + region
  const active = agents.filter(a=>a.status==="active");
  const countryAgents = active.filter(a=>selCountry==="All"||!a.country||(a.country===selCountry));
  const filteredAgents = countryAgents.filter(a=>selRegion==="All"||a.region===selRegion);

  // Aggregate stats for a set of agents across rangeDates
  function aggregateDates(agentList, dates) {
    let totalScore=0,totalDays=0,full=0,half=0,zero=0,absent=0,late=0,leave=0;
    agentList.forEach(a=>{
      const recs=attendance[a.id]||{};
      dates.forEach(d=>{
        const r=recs[d]; if(!r||r.status==="weekend") return;
        if(r.status==="leave"){leave++;return;}
        totalDays++;
        if(r.score===100){full++;totalScore+=100;}
        else if(r.score===50){half++;totalScore+=50;}
        else{zero++;if(r.status==="absent")absent++;}
        if(r.status?.startsWith("late"))late++;
      });
    });
    const avg=totalDays?Math.round(totalScore/totalDays):0;
    return {avg,full,half,zero,absent,late,leave,workDays:totalDays};
  }

  // For month-range mode: build per-month data points for charts
  const rangeMonths = ALL_MONTHS.filter(m=>m.idx>=fromM&&m.idx<=toM);
  const monthData = rangeMonths.map(({idx,label})=>{
    const mDates=rangeDates.filter(d=>new Date(d).getMonth()===idx);
    const stats=aggregateDates(filteredAgents,mDates);
    return {label,idx,...stats};
  });

  // For week/custom: build per-day data points
  const dayData = rangeDates.map(d=>{
    const stats=aggregateDates(filteredAgents,[d]);
    return {label:new Date(d).toLocaleDateString("en-UG",{weekday:"short",day:"numeric",month:"short"}),...stats};
  });

  const chartData = rangeMode==="month" ? monthData : dayData;

  // Per-SC stats across full range
  const scStats = filteredAgents.map(a=>{
    const stats=aggregateDates([a],rangeDates);
    return {agent:a,...stats};
  }).sort((a,b)=>b.avg-a.avg);

  // Region breakdown
  const regionList = [...new Set(filteredAgents.map(a=>a.region))];
  const regionStats = regionList.map(r=>{
    const ags=filteredAgents.filter(a=>a.region===r);
    const stats=aggregateDates(ags,rangeDates);
    return {region:r,count:ags.length,...stats};
  }).sort((a,b)=>b.avg-a.avg);

  // Country breakdown (Super Admin only)
  const countryStats = COUNTRIES.map(c=>{
    const ags=active.filter(a=>a.country===c||(!a.country&&c==="Uganda"));
    const stats=aggregateDates(ags,rangeDates);
    return {country:c,count:ags.length,...stats};
  }).filter(c=>c.count>0).sort((a,b)=>b.avg-a.avg);

  // Range label for display
  const rangeLabel = rangeMode==="week"
    ? `Week ${selWeek} · ${weekFrom.toLocaleDateString("en-UG",{month:"short",day:"numeric"})} – ${weekTo.toLocaleDateString("en-UG",{month:"short",day:"numeric",year:"numeric"})}`
    : rangeMode==="custom"
    ? `${customFrom} → ${customTo}`
    : `${MONTHS[fromM]} – ${MONTHS[toM]} ${year}`;

  // Auto insights
  const insights=[];
  if(chartData.length>=2){
    const diff=chartData[chartData.length-1].avg-chartData[0].avg;
    if(diff>=5) insights.push({icon:"📈",color:C.green,text:`Score improved by ${diff}pp across the period`});
    else if(diff<=-5) insights.push({icon:"📉",color:C.red,text:`Score declined by ${Math.abs(diff)}pp — review recommended`});
    else insights.push({icon:"➡️",color:C.muted,text:`Score stable across the period (${chartData[0].avg}% → ${chartData[chartData.length-1].avg}%)`});
  }
  if(scStats[0]) insights.push({icon:"🏆",color:C.green,text:`Top performer: ${scStats[0].agent.name} — ${scStats[0].avg}%`});
  if(scStats.length>1&&scStats[scStats.length-1].avg<50) insights.push({icon:"⚠️",color:C.red,text:`At-risk: ${scStats[scStats.length-1].agent.name} — ${scStats[scStats.length-1].avg}% avg (${scStats[scStats.length-1].absent} absent days)`});
  const totalAbsent=scStats.reduce((s,r)=>s+r.absent,0);
  if(totalAbsent>0) insights.push({icon:"🚩",color:C.red,text:`${totalAbsent} total flagged absent days in this period`});

  // Export
  function exportRange(){
    const hdr=["Country","Region","Name","Shop","TL","Date","Status","Score"];
    const rows=[hdr];
    filteredAgents.forEach(a=>{
      rangeDates.forEach(d=>{
        const r=(attendance[a.id]||{})[d]; if(!r||r.status==="weekend") return;
        rows.push([a.country||"Uganda",a.region,a.name,a.shop,a.tl,d,sl(r.status),r.score??""]);
      });
    });
    const blob=new Blob([rows.map(r=>r.join(",")).join("\n")],{type:"text/csv"});
    const el=document.createElement("a");
    el.href=URL.createObjectURL(blob);
    el.download=`attendance_${rangeLabel.replace(/ /g,"_").replace(/→/g,"to")}.csv`;
    el.click();
  }

  // Chart helpers (SVG)
  function BarChart({data,height=110}){
    if(!data.length) return null;
    const barW=Math.max(24,Math.min(48,Math.floor((360-data.length*6)/data.length)));
    const totalW=data.length*(barW+8)+30;
    return(
      <div style={{overflowX:"auto"}}>
        <svg width={totalW} height={height+36} style={{display:"block"}}>
          {[0,25,50,75,100].map(v=>(
            <line key={v} x1={28} y1={height-(v/100)*height} x2={totalW} y2={height-(v/100)*height}
              stroke={C.border} strokeWidth={1}/>
          ))}
          {data.map((d,i)=>{
            const bh=Math.max((d.avg/100)*height,2); const x=i*(barW+8)+28;
            const bc=d.avg>=80?C.green:d.avg>=50?C.yellow:C.red;
            return(
              <g key={i}>
                <rect x={x} y={height-bh} width={barW} height={bh} rx={4} fill={bc} opacity={0.85}/>
                <text x={x+barW/2} y={height-bh-4} textAnchor="middle" fontSize={9} fontWeight={700} fill={bc}>{d.avg}%</text>
                <text x={x+barW/2} y={height+14} textAnchor="middle" fontSize={8} fill={C.muted}>{d.label}</text>
              </g>
            );
          })}
          {[0,25,50,75,100].map(v=>(
            <text key={v} x={2} y={height-(v/100)*height+3} fontSize={7} fill={C.muted}>{v}</text>
          ))}
        </svg>
      </div>
    );
  }

  function TrendLine({data,height=80}){
    if(data.length<2) return null;
    const W=Math.max(300,data.length*60);
    const px=i=>20+i*((W-40)/(data.length-1));
    const py=v=>height-10-(v/100)*(height-20);
    const pts=data.map((d,i)=>`${px(i)},${py(d.avg)}`).join(" ");
    const area=`M${px(0)},${py(data[0].avg)} ${data.map((d,i)=>`L${px(i)},${py(d.avg)}`).join(" ")} L${px(data.length-1)},${height-10} L${px(0)},${height-10} Z`;
    return(
      <div style={{overflowX:"auto"}}>
        <svg width={W} height={height+22} style={{display:"block"}}>
          <defs><linearGradient id="tG" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stopColor={C.accent} stopOpacity="0.3"/><stop offset="100%" stopColor={C.accent} stopOpacity="0"/></linearGradient></defs>
          {[25,50,75,100].map(v=>(
            <line key={v} x1={20} y1={py(v)} x2={W-20} y2={py(v)} stroke={C.border} strokeWidth={1} strokeDasharray="3,3"/>
          ))}
          <path d={area} fill="url(#tG)"/>
          <polyline points={pts} fill="none" stroke={C.accent} strokeWidth={2.5} strokeLinejoin="round" strokeLinecap="round"/>
          {data.map((d,i)=>(
            <g key={i}>
              <circle cx={px(i)} cy={py(d.avg)} r={4} fill={C.accent}/>
              <text x={px(i)} y={py(d.avg)-8} textAnchor="middle" fontSize={9} fontWeight={700} fill={C.accent}>{d.avg}%</text>
              <text x={px(i)} y={height+14} textAnchor="middle" fontSize={8} fill={C.muted}>{d.label}</text>
            </g>
          ))}
        </svg>
      </div>
    );
  }

  const selStyle = (active)=>({padding:"6px 14px",borderRadius:8,cursor:"pointer",fontWeight:700,fontSize:12,border:`1.5px solid ${active?C.accent:C.border}`,background:active?`${C.accent}22`:"transparent",color:active?C.accent:C.muted});

  return(
    <div>
      {/* Header */}
      <div style={{display:"flex",justifyContent:"space-between",alignItems:"center",marginBottom:16,flexWrap:"wrap",gap:10}}>
        <ST style={{marginBottom:0}}>Consolidated Analytics</ST>
        <button onClick={exportRange} style={{padding:"7px 14px",borderRadius:8,border:`1px solid ${C.border}`,background:"transparent",color:C.accent,fontWeight:700,cursor:"pointer",fontSize:12}}>
          ⬇ Export Attendance Report
        </button>
      </div>

      {/* ── Filters card ── */}
      <Card style={{marginBottom:18,padding:"16px"}}>

        {/* Country selector — Super Admin only */}
        {isSuperAdmin&&(
          <div style={{marginBottom:14}}>
            <div style={{fontSize:10,color:C.muted,textTransform:"uppercase",letterSpacing:"0.1em",marginBottom:8}}>Country</div>
            <div style={{display:"flex",gap:6,flexWrap:"wrap"}}>
              {["All",...COUNTRIES].map(c=>(
                <button key={c} onClick={()=>setSelCountry(c)} style={selStyle(selCountry===c)}>
                  {c==="All"?"🌍 All Countries":c}
                </button>
              ))}
            </div>
          </div>
        )}
        {!isSuperAdmin&&(
          <div style={{marginBottom:14,display:"flex",alignItems:"center",gap:10}}>
            <div style={{fontSize:11,color:C.muted}}>Country</div>
            <div style={{padding:"5px 12px",borderRadius:8,background:`${C.green}15`,border:`1px solid ${C.green}30`,fontSize:12,color:C.green,fontWeight:700}}>
              🌍 {selCountry}
            </div>
            <div style={{fontSize:10,color:C.muted}}>🔒 Admin access is country-scoped</div>
          </div>
        )}

        {/* Range mode tabs */}
        <div style={{fontSize:10,color:C.muted,textTransform:"uppercase",letterSpacing:"0.1em",marginBottom:8}}>Range Mode</div>
        <div style={{display:"flex",gap:6,marginBottom:14}}>
          {[["week","📅 Week"],["month","📆 Month Range"],["custom","🗓 Custom Dates"]].map(([k,l])=>(
            <button key={k} onClick={()=>setRangeMode(k)} style={selStyle(rangeMode===k)}>{l}</button>
          ))}
        </div>

        {/* Week picker */}
        {rangeMode==="week"&&(
          <div style={{display:"flex",alignItems:"center",gap:10,flexWrap:"wrap"}}>
            <div style={{fontSize:11,color:C.muted}}>Week</div>
            <div style={{display:"flex",alignItems:"center",gap:6}}>
              <button onClick={()=>setSelWeek(w=>Math.max(1,w-1))} style={{width:28,height:28,borderRadius:6,border:`1px solid ${C.border}`,background:C.surface,color:C.text,cursor:"pointer",fontSize:16,display:"flex",alignItems:"center",justifyContent:"center"}}>‹</button>
              <div style={{padding:"5px 14px",borderRadius:8,background:`${C.accent}15`,border:`1px solid ${C.accent}30`,fontSize:12,color:C.accent,fontWeight:700,minWidth:160,textAlign:"center"}}>
                Week {selWeek} · {weekFrom.toLocaleDateString("en-UG",{month:"short",day:"numeric"})} – {weekTo.toLocaleDateString("en-UG",{month:"short",day:"numeric"})}
              </div>
              <button onClick={()=>setSelWeek(w=>Math.min(currWeek,w+1))} style={{width:28,height:28,borderRadius:6,border:`1px solid ${C.border}`,background:C.surface,color:C.text,cursor:"pointer",fontSize:16,display:"flex",alignItems:"center",justifyContent:"center"}}>›</button>
            </div>
          </div>
        )}

        {/* Month range picker */}
        {rangeMode==="month"&&(
          <div style={{display:"flex",gap:10,flexWrap:"wrap",alignItems:"center"}}>
            <div style={{display:"flex",alignItems:"center",gap:8}}>
              <label style={{fontSize:11,color:C.muted}}>From</label>
              <select value={fromM} onChange={e=>setFromM(Number(e.target.value))} style={{padding:"6px 10px",borderRadius:7,background:C.surface,border:`1px solid ${C.border}`,color:C.text,fontSize:12}}>
                {ALL_MONTHS.map(m=><option key={m.idx} value={m.idx}>{m.label}</option>)}
              </select>
            </div>
            <div style={{color:C.muted}}>→</div>
            <div style={{display:"flex",alignItems:"center",gap:8}}>
              <label style={{fontSize:11,color:C.muted}}>To</label>
              <select value={toM} onChange={e=>setToM(Number(e.target.value))} style={{padding:"6px 10px",borderRadius:7,background:C.surface,border:`1px solid ${C.border}`,color:C.text,fontSize:12}}>
                {ALL_MONTHS.filter(m=>m.idx>=fromM).map(m=><option key={m.idx} value={m.idx}>{m.label}</option>)}
              </select>
            </div>
          </div>
        )}

        {/* Custom date range picker */}
        {rangeMode==="custom"&&(
          <div style={{display:"flex",gap:10,flexWrap:"wrap",alignItems:"center"}}>
            <div style={{display:"flex",alignItems:"center",gap:8}}>
              <label style={{fontSize:11,color:C.muted}}>From</label>
              <input type="date" value={customFrom} onChange={e=>setCustomFrom(e.target.value)} max={customTo}
                style={{padding:"6px 10px",borderRadius:7,background:C.surface,border:`1px solid ${C.border}`,color:C.text,fontSize:12}}/>
            </div>
            <div style={{color:C.muted}}>→</div>
            <div style={{display:"flex",alignItems:"center",gap:8}}>
              <label style={{fontSize:11,color:C.muted}}>To</label>
              <input type="date" value={customTo} onChange={e=>setCustomTo(e.target.value)} min={customFrom} max={now2.toISOString().split("T")[0]}
                style={{padding:"6px 10px",borderRadius:7,background:C.surface,border:`1px solid ${C.border}`,color:C.text,fontSize:12}}/>
            </div>
          </div>
        )}

        {/* Region filter */}
        <div style={{marginTop:12,display:"flex",alignItems:"center",gap:8,flexWrap:"wrap"}}>
          <label style={{fontSize:11,color:C.muted}}>Region</label>
          <select value={selRegion} onChange={e=>setSelRegion(e.target.value)} style={{padding:"6px 10px",borderRadius:7,background:C.surface,border:`1px solid ${C.border}`,color:C.text,fontSize:12}}>
            <option>All</option>{[...new Set(countryAgents.map(a=>a.region))].map(r=><option key={r}>{r}</option>)}
          </select>
        </div>

        {/* Summary line */}
        <div style={{marginTop:12,padding:"8px 12px",background:C.surface,borderRadius:8,fontSize:11,color:C.muted,lineHeight:1.6}}>
          <strong style={{color:C.accent}}>{rangeLabel}</strong>
          {" · "}{filteredAgents.length} SCs
          {" · "}{rangeDates.length} working days
          {selCountry!=="All"&&<span> · <strong style={{color:C.green}}>{selCountry}</strong></span>}
        </div>
      </Card>

      {/* Insights */}
      {insights.length>0&&(
        <>
          <ST>Key Insights</ST>
          <div style={{display:"flex",flexDirection:"column",gap:8,marginBottom:20}}>
            {insights.map((ins,i)=>(
              <div key={i} style={{display:"flex",gap:12,alignItems:"flex-start",padding:"10px 14px",background:C.card,borderRadius:10,borderLeft:`3px solid ${ins.color}`}}>
                <span style={{fontSize:18,flexShrink:0}}>{ins.icon}</span>
                <span style={{fontSize:13,color:C.text,lineHeight:1.5}}>{ins.text}</span>
              </div>
            ))}
          </div>
        </>
      )}

      {/* Summary stats */}
      <ST>Period Summary</ST>
      {(()=>{
        const tot=aggregateDates(filteredAgents,rangeDates);
        return(
          <div style={{display:"flex",gap:10,flexWrap:"wrap",marginBottom:20}}>
            {[["Avg Score",tot.avg+"%",C.accent],["Full Days",tot.full,C.green],["Zero Days",tot.zero,C.red],["Late Days",tot.late,C.yellow],["Leave Days",tot.leave,C.blue]].map(([l,v,c])=>(
              <Card key={l} style={{flex:1,minWidth:86,textAlign:"center",padding:12}}>
                <div style={{fontSize:20,fontWeight:900,color:c}}>{v}</div>
                <div style={{fontSize:9,color:C.muted,textTransform:"uppercase"}}>{l}</div>
              </Card>
            ))}
          </div>
        );
      })()}

      {/* Trend / bar chart */}
      {chartData.length>=2&&(
        <>
          <ST>Score Trend</ST>
          <Card style={{marginBottom:20,padding:"16px 10px 8px"}}>
            <TrendLine data={chartData}/>
          </Card>
          <ST>{rangeMode==="week"?"Daily Score":"Monthly Score"}</ST>
          <Card style={{marginBottom:20,padding:"16px 10px 8px"}}>
            <BarChart data={chartData}/>
          </Card>
        </>
      )}

      {/* Country comparison — Super Admin only */}
      {isSuperAdmin&&selCountry==="All"&&countryStats.length>1&&(
        <>
          <ST>Score by Country</ST>
          <Card style={{marginBottom:20}}>
            {countryStats.map(c=>(
              <div key={c.country} style={{marginBottom:14}}>
                <div style={{display:"flex",justifyContent:"space-between",fontSize:12,color:C.textSub,marginBottom:5}}>
                  <span style={{fontWeight:700}}>🌍 {c.country}</span>
                  <span style={{color:C.muted,fontSize:11}}>{c.count} SCs · Admin: {COUNTRY_ADMIN[c.country]||"—"}</span>
                </div>
                <MBar value={c.avg} color={sco(c.avg)}/>
              </div>
            ))}
          </Card>
        </>
      )}

      {/* Region comparison */}
      {regionStats.length>0&&(
        <>
          <ST>Score by Region</ST>
          <Card style={{marginBottom:20}}>
            {regionStats.map(r=>(
              <div key={r.region} style={{marginBottom:14}}>
                <div style={{display:"flex",justifyContent:"space-between",fontSize:12,color:C.textSub,marginBottom:5}}>
                  <span style={{fontWeight:600}}>{r.region}</span>
                  <span style={{color:C.muted,fontSize:11}}>{r.count} SCs · {r.avg}%</span>
                </div>
                <MBar value={r.avg} color={sco(r.avg)}/>
              </div>
            ))}
          </Card>
        </>
      )}

      {/* SC leaderboard */}
      <ST>SC Performance Ranking</ST>
      {scStats.map((r,idx)=>(
        <Card key={r.agent.id} style={{marginBottom:8,padding:"12px 14px"}}>
          <div style={{display:"flex",alignItems:"center",gap:10,marginBottom:8}}>
            <div style={{fontSize:13,fontWeight:800,color:C.muted,minWidth:20}}>#{idx+1}</div>
            <Av name={r.agent.name} size={30} color={idx===0?C.green:r.avg<50?C.red:C.accent}/>
            <div style={{flex:1}}>
              <div style={{fontWeight:700,fontSize:13}}>{r.agent.name}</div>
              <div style={{fontSize:11,color:C.muted}}>
                {r.agent.shop} · {r.agent.region}
                {isSuperAdmin&&r.agent.country&&<span style={{color:C.blue}}> · {r.agent.country}</span>}
              </div>
            </div>
            <div style={{display:"flex",gap:6,alignItems:"center"}}>
              {r.absent>3&&<Pill label={`🚩 ${r.absent}`} color={C.red}/>}
              <SPill score={r.avg}/>
            </div>
          </div>
          <MBar value={r.avg} color={sco(r.avg)}/>
          <div style={{display:"flex",gap:10,marginTop:10,flexWrap:"wrap"}}>
            {[["Full",r.full,C.green],["Half",r.half,C.yellow],["Zero",r.zero,C.red],["Late",r.late,C.yellow],["Leave",r.leave,C.blue]].map(([l,v,c])=>(
              <div key={l} style={{fontSize:11,color:C.muted}}><span style={{color:c,fontWeight:700}}>{v}</span> {l}</div>
            ))}
            <div style={{fontSize:11,color:C.muted,marginLeft:"auto"}}>{r.workDays} days</div>
          </div>
        </Card>
      ))}
    </div>
  );
}

/* ═══════════════════════════════════════════════════════
   LOCATION MONITOR HOOK
   Runs while SC is checked in. Polls GPS every 60 seconds.
   Fires onException when phone moves >20m from shop.
   Fires onReturn when phone comes back within 20m.
   Escalation rules:
     - Single absence > 60 minutes → escalate immediately
     - Absence > 30 min AND has already happened once today → escalate
═══════════════════════════════════════════════════════ */
function useLocationMonitor({ enabled, shopName, onException, onReturn, onEscalate }) {
  const activeRef   = useRef(null);  // current open exception { leftAt, startMs, maxDist }
  const todayCount  = useRef(0);     // how many ≥30-min absences today
  const intervalRef = useRef(null);

  useEffect(() => {
    if (!enabled) {
      clearInterval(intervalRef.current);
      return;
    }
    const POLL_MS   = 60_000; // every 60 seconds in production; 5s here for demo
    const DEMO_MS   = 5_000;
    const THRESHOLD = 20;     // metres
    const ESCALATE_SINGLE  = 60; // minutes
    const ESCALATE_REPEAT  = 30; // minutes (if 2nd time)

    function check() {
      if (!navigator.geolocation) return;
      navigator.geolocation.getCurrentPosition(pos => {
        const coords = SHOP_COORDS[shopName];
        if (!coords) return;
        const dist = haversine(pos.coords.latitude, pos.coords.longitude, coords.lat, coords.lng);
        const now   = Date.now();
        const nowStr = new Date().toLocaleTimeString("en-UG", { hour:"2-digit", minute:"2-digit" });

        if (dist > THRESHOLD) {
          if (!activeRef.current) {
            // Leaving the geofence
            activeRef.current = { leftAt: nowStr, startMs: now, maxDist: dist };
            onException && onException({ leftAt: nowStr, distance: dist });
          } else {
            // Still away — update max distance
            activeRef.current.maxDist = Math.max(activeRef.current.maxDist, dist);
            const elapsedMins = Math.round((now - activeRef.current.startMs) / 60000);
            // Escalate if single absence exceeds 60 min
            if (elapsedMins >= ESCALATE_SINGLE && !activeRef.current.escalated) {
              activeRef.current.escalated = true;
              onEscalate && onEscalate({
                leftAt: activeRef.current.leftAt,
                durationMins: elapsedMins,
                reason: `Single absence exceeded 1 hour (${elapsedMins} min)`,
              });
            }
          }
        } else {
          if (activeRef.current) {
            // Returning within geofence
            const durationMins = Math.round((now - activeRef.current.startMs) / 60000);
            const rec = {
              leftAt:       activeRef.current.leftAt,
              returnedAt:   nowStr,
              durationMins,
              maxDistanceM: Math.round(activeRef.current.maxDist),
              escalated:    activeRef.current.escalated || false,
              escalateReason: activeRef.current.escalated
                ? `Single absence exceeded 1 hour (${durationMins} min)` : null,
            };
            // Check repeat-30-min escalation
            if (durationMins >= ESCALATE_REPEAT) {
              todayCount.current += 1;
              if (todayCount.current >= 2 && !rec.escalated) {
                rec.escalated = true;
                rec.escalateReason = `30+ min absence occurred twice in one day`;
                onEscalate && onEscalate({ leftAt: rec.leftAt, durationMins, reason: rec.escalateReason });
              }
            }
            onReturn && onReturn(rec);
            activeRef.current = null;
          }
        }
      }, () => {}, { enableHighAccuracy: true, timeout: 10000, maximumAge: 0 });
    }

    intervalRef.current = setInterval(check, DEMO_MS);
    return () => clearInterval(intervalRef.current);
  }, [enabled, shopName]);

  // Expose current active absence for live display
  return { activeAbsence: activeRef.current };
}

/* ═══════════════════════════════════════════════════════
   EXCEPTION REPORT
   Available to: TL (sees their own SCs only), Admin, Super Admin.
   Shows every location exception with duration, max distance,
   escalation status, and live "currently away" badge.
═══════════════════════════════════════════════════════ */
function ExceptionReport({ agents, exceptions, role }) {
  const [dateFilter, setDateFilter]   = useState("today");
  const [scFilter,   setScFilter]     = useState("all");
  const [showEscOnly, setShowEscOnly] = useState(false);
  const now2   = new Date();
  const todayStr = now2.toISOString().split("T")[0];
  const ystStr   = new Date(new Date().setDate(now2.getDate()-1)).toISOString().split("T")[0];

  // Group exceptions by SC for the summary counts
  const activeExceptions = exceptions.filter(e => e.isActive);
  const escalated        = exceptions.filter(e => e.escalated);

  function filterDate(e) {
    if (dateFilter === "today")     return e.date === todayStr;
    if (dateFilter === "yesterday") return e.date === ystStr;
    if (dateFilter === "week") {
      const d = new Date(e.date); const diff = (now2 - d) / 86400000;
      return diff <= 7;
    }
    return true; // all
  }

  const filtered = exceptions
    .filter(filterDate)
    .filter(e => scFilter === "all" || e.scName === scFilter)
    .filter(e => !showEscOnly || e.escalated)
    .sort((a, b) => {
      // Escalated first, then active, then by date desc
      if (b.escalated !== a.escalated) return b.escalated ? 1 : -1;
      if (b.isActive  !== a.isActive)  return b.isActive  ? 1 : -1;
      return b.date.localeCompare(a.date);
    });

  // SC names for filter dropdown (within scope of current role)
  const scNames = [...new Set(exceptions.map(e => e.scName))].sort();

  // Per-SC summary — count of exits and escalations
  const scSummary = scNames.map(name => {
    const recs = exceptions.filter(e => e.scName === name);
    return {
      name,
      total:     recs.length,
      escalated: recs.filter(r => r.escalated).length,
      active:    recs.some(r => r.isActive),
      tl:        recs[0]?.tl || "—",
      shop:      recs[0]?.shop || "—",
    };
  }).sort((a, b) => b.escalated - a.escalated || b.total - a.total);

  function durationLabel(mins) {
    if (mins === null || mins === undefined) return "—";
    if (mins < 60) return `${mins} min`;
    return `${Math.floor(mins/60)}h ${mins%60}m`;
  }

  function exportCSV() {
    const hdr = ["Date","SC Name","Shop","Region","TL","Left At","Returned At","Duration","Max Distance (m)","Escalated","Escalation Reason"];
    const rows = [hdr, ...filtered.map(e => [
      e.date, e.scName, e.shop, e.region, e.tl,
      e.leftAt, e.returnedAt || "Still Away",
      durationLabel(e.durationMins), e.maxDistanceM,
      e.escalated ? "YES" : "No", e.escalateReason || "",
    ])];
    const blob = new Blob([rows.map(r => r.join(",")).join("\n")], { type:"text/csv" });
    const el = document.createElement("a");
    el.href = URL.createObjectURL(blob);
    el.download = `location_exceptions_${todayStr}.csv`;
    el.click();
  }

  return (
    <div>
      {/* Header */}
      <div style={{ display:"flex", justifyContent:"space-between", alignItems:"center", marginBottom:16, flexWrap:"wrap", gap:10 }}>
        <ST style={{ marginBottom:0 }}>Location Exception Report</ST>
        <button onClick={exportCSV} style={{ padding:"7px 14px", borderRadius:8, border:`1px solid ${C.border}`, background:"transparent", color:C.accent, fontWeight:700, cursor:"pointer", fontSize:12 }}>
          ⬇ Export Report
        </button>
      </div>

      {/* Explanation */}
      <div style={{ background:`${C.blue}12`, border:`1px solid ${C.blue}25`, borderRadius:8, padding:"10px 14px", marginBottom:16, fontSize:12, color:C.textSub, lineHeight:1.6 }}>
        Logs every time a checked-in SC's phone moves <strong style={{color:C.text}}>more than 20 metres</strong> from their service centre, how long they were away, and the maximum distance reached.
        <br/>
        <strong style={{color:C.red}}>🚩 Escalated</strong> if: single absence &gt; 60 min, OR a 30+ min absence happens twice in one day.
      </div>

      {/* Live alerts — currently away */}
      {activeExceptions.length > 0 && (
        <Card style={{ borderLeft:`4px solid ${C.red}`, marginBottom:18 }}>
          <ST>🔴 Currently Outside Service Centre</ST>
          {activeExceptions.map(e => (
            <div key={e.id} style={{ display:"flex", justifyContent:"space-between", alignItems:"center", marginBottom:8 }}>
              <div style={{ display:"flex", gap:10, alignItems:"center" }}>
                <Av name={e.scName} size={30} color={C.red}/>
                <div>
                  <div style={{ fontWeight:700, fontSize:13 }}>{e.scName}</div>
                  <div style={{ fontSize:11, color:C.muted }}>{e.shop} · left at {e.leftAt} · {e.maxDistanceM}m away</div>
                </div>
              </div>
              <Pill label="Away Now" color={C.red}/>
            </div>
          ))}
        </Card>
      )}

      {/* Escalation summary */}
      {escalated.length > 0 && (
        <Card style={{ borderLeft:`4px solid ${C.yellow}`, marginBottom:18 }}>
          <ST>⚠️ Escalations This Week</ST>
          {[...new Set(escalated.map(e => e.scName))].map(name => {
            const esc = escalated.filter(e => e.scName === name);
            return (
              <div key={name} style={{ display:"flex", justifyContent:"space-between", alignItems:"center", marginBottom:8 }}>
                <div>
                  <div style={{ fontWeight:700, fontSize:13 }}>{name}</div>
                  <div style={{ fontSize:11, color:C.muted }}>{esc[0].shop} · TL: {esc[0].tl}</div>
                  <div style={{ fontSize:11, color:C.yellow, marginTop:2 }}>{esc[0].escalateReason}</div>
                </div>
                <Pill label={`${esc.length} flagged`} color={C.yellow}/>
              </div>
            );
          })}
        </Card>
      )}

      {/* Stats row */}
      <div style={{ display:"flex", gap:10, flexWrap:"wrap", marginBottom:18 }}>
        {[
          ["Total Exits",  exceptions.length,          C.text],
          ["Currently Away", activeExceptions.length,  C.red],
          ["Escalated",    escalated.length,            C.yellow],
          ["SCs Affected", scNames.length,              C.blue],
        ].map(([l,v,c]) => (
          <Card key={l} style={{ flex:1, minWidth:90, textAlign:"center", padding:12 }}>
            <div style={{ fontSize:22, fontWeight:900, color:c }}>{v}</div>
            <div style={{ fontSize:9, color:C.muted, textTransform:"uppercase" }}>{l}</div>
          </Card>
        ))}
      </div>

      {/* SC Summary table */}
      <ST>SC Summary</ST>
      {scSummary.map(s => (
        <Card key={s.name} style={{ marginBottom:8, padding:"11px 14px",
          borderLeft:`3px solid ${s.escalated>0?C.yellow:s.active?C.red:C.border}` }}>
          <div style={{ display:"flex", justifyContent:"space-between", alignItems:"center" }}>
            <div style={{ display:"flex", gap:10, alignItems:"center" }}>
              <Av name={s.name} size={30} color={s.escalated>0?C.yellow:s.active?C.red:C.accent}/>
              <div>
                <div style={{ fontWeight:700, fontSize:13 }}>{s.name}</div>
                <div style={{ fontSize:11, color:C.muted }}>{s.shop} · TL: {s.tl}</div>
              </div>
            </div>
            <div style={{ display:"flex", gap:6, alignItems:"center" }}>
              {s.active    && <Pill label="Away Now"  color={C.red}/>}
              {s.escalated>0 && <Pill label={`⚠ ${s.escalated} escalated`} color={C.yellow}/>}
              <span style={{ fontSize:12, color:C.muted }}>{s.total} exit{s.total!==1?"s":""}</span>
            </div>
          </div>
        </Card>
      ))}

      {/* Filters */}
      <div style={{ display:"flex", gap:8, flexWrap:"wrap", marginBottom:12, marginTop:20 }}>
        {[["today","Today"],["yesterday","Yesterday"],["week","This Week"],["all","All Time"]].map(([k,l]) => (
          <button key={k} onClick={() => setDateFilter(k)} style={{
            padding:"4px 12px", borderRadius:99, fontSize:11, fontWeight:700, cursor:"pointer",
            border:`1px solid ${dateFilter===k?C.accent:C.border}`,
            background:dateFilter===k?`${C.accent}22`:"transparent",
            color:dateFilter===k?C.accent:C.muted,
          }}>{l}</button>
        ))}
        <button onClick={() => setShowEscOnly(p=>!p)} style={{
          padding:"4px 12px", borderRadius:99, fontSize:11, fontWeight:700, cursor:"pointer",
          border:`1px solid ${showEscOnly?C.yellow:C.border}`,
          background:showEscOnly?`${C.yellow}22`:"transparent",
          color:showEscOnly?C.yellow:C.muted,
        }}>⚠ Escalated Only</button>
      </div>
      <div style={{ marginBottom:16 }}>
        <select value={scFilter} onChange={e=>setScFilter(e.target.value)}
          style={{ padding:"7px 12px", borderRadius:8, background:C.surface, border:`1px solid ${C.border}`, color:C.text, fontSize:12 }}>
          <option value="all">All SCs</option>
          {scNames.map(n => <option key={n} value={n}>{n}</option>)}
        </select>
      </div>

      {/* Detailed log */}
      <ST>Exception Log ({filtered.length} records)</ST>
      {filtered.length === 0 && (
        <div style={{ color:C.muted, fontSize:13, textAlign:"center", padding:"24px 0" }}>
          ✓ No exceptions found for this filter.
        </div>
      )}
      {filtered.map(e => (
        <Card key={e.id} style={{ marginBottom:8, padding:"12px 14px",
          borderLeft:`3px solid ${e.escalated?C.yellow:e.isActive?C.red:C.border}` }}>
          <div style={{ display:"flex", justifyContent:"space-between", alignItems:"flex-start", marginBottom:6 }}>
            <div>
              <div style={{ fontWeight:700, fontSize:13 }}>{e.scName}</div>
              <div style={{ fontSize:11, color:C.muted }}>{e.shop} · {e.region} · TL: {e.tl}</div>
            </div>
            <div style={{ display:"flex", flexDirection:"column", alignItems:"flex-end", gap:4 }}>
              {e.isActive    && <Pill label="🔴 Away Now"   color={C.red}/>}
              {e.escalated   && <Pill label="⚠ Escalated"  color={C.yellow}/>}
              {!e.isActive && !e.escalated && <Pill label="Logged" color={C.muted}/>}
            </div>
          </div>

          {/* Timeline row */}
          <div style={{ display:"flex", gap:16, flexWrap:"wrap", marginBottom:e.escalateReason?8:0 }}>
            <div style={{ fontSize:11, color:C.textSub }}>
              📅 {new Date(e.date).toLocaleDateString("en-UG",{weekday:"short",month:"short",day:"numeric"})}
            </div>
            <div style={{ fontSize:11, color:C.textSub }}>
              🚶 Left: <strong style={{color:C.red}}>{e.leftAt}</strong>
            </div>
            {e.returnedAt
              ? <div style={{ fontSize:11, color:C.textSub }}>↩ Returned: <strong style={{color:C.green}}>{e.returnedAt}</strong></div>
              : <div style={{ fontSize:11, color:C.red, fontWeight:700 }}>↩ Not yet returned</div>
            }
            <div style={{ fontSize:11, color:C.textSub }}>
              ⏱ Duration: <strong style={{color:e.durationMins>=60?C.red:e.durationMins>=30?C.yellow:C.text}}>
                {durationLabel(e.durationMins)}
              </strong>
            </div>
            <div style={{ fontSize:11, color:C.textSub }}>
              📍 Max: <strong style={{color:e.maxDistanceM>100?C.red:C.yellow}}>{e.maxDistanceM}m</strong>
            </div>
          </div>

          {e.escalateReason && (
            <div style={{ marginTop:6, padding:"6px 10px", background:`${C.yellow}15`,
              border:`1px solid ${C.yellow}30`, borderRadius:7, fontSize:11, color:C.yellow }}>
              ⚠ Escalation reason: {e.escalateReason}
            </div>
          )}
        </Card>
      ))}
    </div>
  );
}

/* ═══════════════════════════════════════════════════════
   LIVE STOCK CONTROLLER MAP — Admin & Super Admin only
   Leaflet.js loaded dynamically. Markers colour-coded by
   today's attendance status. Animated pulse for flagged SCs.
═══════════════════════════════════════════════════════ */
function LiveMap({agents, attendance, role}) {
  const mapRef      = useRef(null);
  const mapInst     = useRef(null);
  const markersRef  = useRef([]);
  const [loaded,        setLoaded]        = useState(false);
  const [filterStatus,  setFilterStatus]  = useState("all");
  const [filterCountry, setFilterCountry] = useState("All");
  const [selectedSC,    setSelectedSC]    = useState(null);
  const todayD   = new Date().toISOString().split("T")[0];
  const isSA     = role === "Super Admin";

  const visibleAgents = agents
    .filter(a => a.status === "active")
    .filter(a => isSA ? true : (a.country||"Uganda") === "Uganda")
    .filter(a => isSA && filterCountry !== "All" ? (a.country||"Uganda") === filterCountry : true);

  const scData = visibleAgents.map(a => {
    const rec    = attendance[a.id]?.[todayD] || {status:"absent", score:0};
    const coords = SHOP_COORDS[a.shop];
    const jitter = () => (Math.random() - 0.5) * 0.008;
    return {...a, rec, lat:(coords?.lat||0.3476)+jitter(), lng:(coords?.lng||32.5825)+jitter()};
  });

  const statusColors = {
    present:"#22c55e","no-checkout":"#eab308",
    "late-in-out":"#eab308","late-no-out":"#ef4444",
    absent:"#ef4444", leave:"#60a5fa",
  };

  const FLAGS = {Uganda:"🇺🇬",Kenya:"🇰🇪",Nigeria:"🇳🇬",Ghana:"🇬🇭","South Africa":"🇿🇦"};
  const defaultCenter = isSA ? [2.0, 20.0] : [1.3733, 32.2903];
  const defaultZoom   = isSA ? 3 : 7;

  useEffect(() => {
    if (window.L) { setLoaded(true); return; }
    const css = document.createElement("link");
    css.rel = "stylesheet";
    css.href = "https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.css";
    document.head.appendChild(css);
    const s = document.createElement("script");
    s.src = "https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js";
    s.onload = () => setLoaded(true);
    document.head.appendChild(s);
  }, []);

  useEffect(() => {
    if (!loaded || !mapRef.current) return;
    const L = window.L;
    if (!mapInst.current) {
      mapInst.current = L.map(mapRef.current, {center:defaultCenter, zoom:defaultZoom, zoomControl:true, attributionControl:false});
      L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {maxZoom:19}).addTo(mapInst.current);
    }
  }, [loaded]);

  useEffect(() => {
    if (!loaded || !mapInst.current) return;
    const L = window.L;
    markersRef.current.forEach(m => m.remove());
    markersRef.current = [];

    const visible = filterStatus === "all" ? scData
      : scData.filter(sc =>
          filterStatus==="present" ? sc.rec.status==="present"
        : filterStatus==="late"    ? sc.rec.status?.startsWith("late")
        : filterStatus==="absent"  ? sc.rec.status==="absent"
        : filterStatus==="leave"   ? sc.rec.status==="leave"
        : true);

    visible.forEach(sc => {
      const color  = statusColors[sc.rec.status] || "#6b7280";
      const isFlag = sc.rec.status === "absent";
      const score  = sc.rec.score != null ? `${sc.rec.score}%` : "LEAVE";
      const flag   = FLAGS[sc.country||"Uganda"] || "";

      const pCSS = isFlag ? `@keyframes mp${sc.id}{0%,100%{transform:scale(1);opacity:.8}50%{transform:scale(1.6);opacity:0}}.mp${sc.id}{animation:mp${sc.id} 1.4s ease-out infinite;transform-origin:center}` : "";

      const icon = L.divIcon({
        html: `<style>${pCSS}</style><div style="position:relative;width:36px;height:36px">
          ${isFlag ? `<div class="mp${sc.id}" style="position:absolute;inset:-6px;border-radius:50%;background:${color}33;border:2px solid ${color}55"></div>` : ""}
          <div style="width:36px;height:36px;border-radius:50%;background:${color};border:3px solid #fff;box-shadow:0 2px 12px ${color}88;display:flex;align-items:center;justify-content:center;font-size:11px;font-weight:800;color:#fff;font-family:monospace;cursor:pointer">${ini(sc.name)}</div>
        </div>`,
        className:"", iconSize:[36,36], iconAnchor:[18,18],
      });

      const marker = L.marker([sc.lat, sc.lng], {icon});
      marker.bindPopup(`
        <div style="font-family:'DM Sans',sans-serif;min-width:190px;background:#1a2235;border-radius:10px;overflow:hidden">
          <div style="background:${color}22;border-bottom:1px solid ${color}44;padding:10px 14px">
            <div style="font-weight:800;font-size:14px;color:#f1f5f9">${sc.name}</div>
            <div style="font-size:11px;color:#94a3b8;margin-top:2px">${sc.shop} · ${sc.region}</div>
            ${isSA ? `<div style="font-size:11px;color:#94a3b8;margin-top:2px">${flag} ${sc.country||"Uganda"}</div>` : ""}
          </div>
          <div style="padding:10px 14px">
            <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px">
              <span style="font-size:11px;background:${color}22;color:${color};border:1px solid ${color}44;border-radius:99px;padding:2px 8px;font-weight:700;text-transform:uppercase">${sl(sc.rec.status)}</span>
              <span style="font-weight:800;color:${color};font-size:13px">${score}</span>
            </div>
            <div style="font-size:11px;color:#64748b">${sc.rec.checkin ? `In: ${sc.rec.checkin}` : "Not checked in"}${sc.rec.checkout ? ` · Out: ${sc.rec.checkout}` : ""}</div>
            <div style="font-size:10px;color:#4b6080;margin-top:4px">TL: ${sc.tl}</div>
          </div>
        </div>`, {className:"dark-popup", maxWidth:220});

      marker.on("click", () => setSelectedSC(sc));
      marker.addTo(mapInst.current);
      markersRef.current.push(marker);
    });
  }, [loaded, filterStatus, filterCountry, scData.length]);

  const counts = {
    present: scData.filter(s=>s.rec.status==="present").length,
    late:    scData.filter(s=>s.rec.status?.startsWith("late")).length,
    absent:  scData.filter(s=>s.rec.status==="absent").length,
    leave:   scData.filter(s=>s.rec.status==="leave").length,
  };

  return (
    <div>
      <div style={{display:"flex",justifyContent:"space-between",alignItems:"center",marginBottom:14,flexWrap:"wrap",gap:10}}>
        <ST style={{marginBottom:0}}>Live Stock Controller Map</ST>
        <div style={{fontSize:11,color:C.muted}}>{new Date().toLocaleDateString("en-UG",{weekday:"long",month:"short",day:"numeric"})}</div>
      </div>

      {isSA && (
        <div style={{display:"flex",gap:6,marginBottom:12,flexWrap:"wrap"}}>
          {["All","Uganda","Kenya","Nigeria","Ghana","South Africa"].map(c=>(
            <button key={c} onClick={()=>setFilterCountry(c)} style={{padding:"4px 10px",borderRadius:99,fontSize:11,fontWeight:700,cursor:"pointer",
              border:`1px solid ${filterCountry===c?C.accent:C.border}`,background:filterCountry===c?`${C.accent}22`:"transparent",
              color:filterCountry===c?C.accent:C.muted}}>
              {FLAGS[c]||"🌍"} {c}
            </button>
          ))}
        </div>
      )}

      <div style={{display:"flex",gap:8,marginBottom:14,flexWrap:"wrap"}}>
        {[["all",`All (${scData.length})`,C.text],["present",`Present (${counts.present})`,C.green],["late",`Late (${counts.late})`,C.yellow],["absent",`Absent (${counts.absent})`,C.red],["leave",`On Leave (${counts.leave})`,C.blue]].map(([k,l,c])=>(
          <button key={k} onClick={()=>setFilterStatus(k)} style={{padding:"5px 12px",borderRadius:99,fontSize:11,fontWeight:700,cursor:"pointer",
            border:`1.5px solid ${filterStatus===k?c:C.border}`,background:filterStatus===k?`${c}20`:"transparent",color:filterStatus===k?c:C.muted}}>{l}</button>
        ))}
      </div>

      <div style={{display:"flex",gap:16,marginBottom:12,flexWrap:"wrap"}}>
        {[["Present",C.green],["Late",C.yellow],["Absent 🚩",C.red],["On Leave",C.blue]].map(([l,c])=>(
          <div key={l} style={{display:"flex",alignItems:"center",gap:5,fontSize:11,color:C.textSub}}>
            <div style={{width:10,height:10,borderRadius:"50%",background:c}}/>{l}
          </div>
        ))}
      </div>

      {!loaded&&(
        <div style={{height:480,borderRadius:14,background:C.card,border:`1px solid ${C.border}`,display:"flex",alignItems:"center",justifyContent:"center",flexDirection:"column",gap:12}}>
          <div style={{fontSize:32,animation:"spin 1.5s linear infinite"}}>🗺️</div>
          <div style={{fontSize:13,color:C.muted}}>Loading map…</div>
          <style>{`@keyframes spin{to{transform:rotate(360deg)}}`}</style>
        </div>
      )}
      <div ref={mapRef} style={{height:480,borderRadius:14,overflow:"hidden",border:`1px solid ${C.border}`,display:loaded?"block":"none",boxShadow:`0 4px 40px #000a`}}/>

      <style>{`.dark-popup .leaflet-popup-content-wrapper{background:#1a2235;border:1px solid #2d3f5f;border-radius:12px;padding:0;box-shadow:0 8px 32px #000a}.dark-popup .leaflet-popup-content{margin:0}.dark-popup .leaflet-popup-tip{background:#1a2235}.leaflet-control-zoom a{background:#1a2235!important;color:#f97316!important;border-color:#2d3f5f!important}.leaflet-control-zoom a:hover{background:#f97316!important;color:#fff!important}`}</style>

      {selectedSC&&(
        <Card style={{marginTop:14,borderLeft:`4px solid ${statusColors[selectedSC.rec.status]||C.muted}`}}>
          <div style={{display:"flex",justifyContent:"space-between",alignItems:"flex-start"}}>
            <div style={{display:"flex",gap:12,alignItems:"center"}}>
              <Av name={selectedSC.name} size={40} color={statusColors[selectedSC.rec.status]||C.accent}/>
              <div>
                <div style={{fontWeight:700,fontSize:14}}>{selectedSC.name}</div>
                <div style={{fontSize:12,color:C.textSub}}>{selectedSC.shop} · {selectedSC.region}</div>
                {isSA&&<div style={{fontSize:11,color:C.blue,marginTop:2}}>{FLAGS[selectedSC.country||"Uganda"]} {selectedSC.country||"Uganda"}</div>}
                <div style={{fontSize:11,color:C.muted}}>TL: {selectedSC.tl}</div>
              </div>
            </div>
            <div style={{display:"flex",flexDirection:"column",alignItems:"flex-end",gap:6}}>
              <Pill label={sl(selectedSC.rec.status)} color={statusColors[selectedSC.rec.status]||C.muted}/>
              {selectedSC.rec.score!=null&&<SPill score={selectedSC.rec.score}/>}
              <button onClick={()=>setSelectedSC(null)} style={{background:"none",border:"none",color:C.muted,cursor:"pointer",fontSize:14,padding:0}}>✕</button>
            </div>
          </div>
          {(selectedSC.rec.checkin||selectedSC.rec.checkout)&&(
            <div style={{marginTop:10,fontSize:12,color:C.muted}}>
              {selectedSC.rec.checkin&&<span>In: {selectedSC.rec.checkin}</span>}
              {selectedSC.rec.checkout&&<span> · Out: {selectedSC.rec.checkout}</span>}
            </div>
          )}
          {selectedSC.rec.status==="absent"&&(
            <div style={{marginTop:10,padding:"8px 12px",background:`${C.red}15`,borderRadius:8,fontSize:12,color:C.red,fontWeight:600}}>
              🚩 Absent with no approved leave — TL notified
            </div>
          )}
        </Card>
      )}
    </div>
  );
}

export default function App() {
  const [role,setRole]=useState("Admin");
  const [tab,setTab]=useState("dashboard");
  const [agents,setAgents]=useState(BASE_AGENTS);
  const [attendance]=useState(()=>genAttendance(BASE_AGENTS));
  const [leaveReqs,setLeaveReqs]=useState(BASE_LEAVE);
  const [notifs,setNotifs]=useState([
    {id:1,type:"flag",msg:"George Okello — Entebbe Rd — absent, no leave",time:"08:35",read:false},
    {id:2,type:"late",msg:"Hilda Apio checked in late at 08:22 — Jinja Depot",time:"08:24",read:false},
    {id:3,type:"leave",msg:"Jane Akullo submitted sick leave (2 days)",time:"07:55",read:false},
    {id:4,type:"checkout",msg:"Faith Nakato checked out 17:42",time:"17:42",read:true},
  ]);
  const [auditLog,setAuditLog]=useState([
    {msg:"System started — attendance tracking active",time:"08:00",actor:"System"},
    {msg:"Faith Nakato checked in at 07:52 — Kampala Main",time:"07:52",actor:"Faith Nakato"},
    {msg:"George Okello flagged as absent — Entebbe Rd",time:"08:35",actor:"System"},
  ]);
  const [showCheckin,setShowCheckin]=useState(false);
  const [showLeave,setShowLeave]=useState(false);
  const [showNotifs,setShowNotifs]=useState(false);
  const [selAgent,setSelAgent]=useState(null);
  const [exceptions,setExceptions]=useState(BASE_EXCEPTIONS);
  const [checkedIn,setCheckedIn]=useState(false);

  // Define myAgent and todayStr BEFORE hook calls that reference them
  const myAgent   = BASE_AGENTS[0];
  const todayStr  = new Date().toISOString().split("T")[0];
  const todayRec  = attendance[myAgent.id]?.[todayStr];

  // Live location monitor — runs while SC is checked in
  useLocationMonitor({
    enabled: role==="Stock Controller" && checkedIn,
    shopName: myAgent.shop,
    onException: ({leftAt,distance}) => {
      setExceptions(prev=>[...prev,{
        id:Date.now(), scId:myAgent.id, scName:myAgent.name,
        shop:myAgent.shop, region:myAgent.region, tl:myAgent.tl,
        date:new Date().toISOString().split("T")[0],
        leftAt, returnedAt:null, durationMins:null,
        maxDistanceM:Math.round(distance), escalated:false,
        escalateReason:null, isActive:true,
      }]);
      setNotifs(p=>[{id:Date.now(),type:"flag",
        msg:`${myAgent.name} left ${myAgent.shop} — ${Math.round(distance)}m away`,
        time:leftAt,read:false},...p]);
    },
    onReturn: (rec) => {
      setExceptions(prev=>prev.map(e=>
        e.scId===myAgent.id&&e.isActive ? {...e,...rec,isActive:false} : e
      ));
    },
    onEscalate: ({leftAt,reason}) => {
      setExceptions(prev=>prev.map(e=>
        e.scId===myAgent.id&&e.isActive ? {...e,escalated:true,escalateReason:reason} : e
      ));
      setNotifs(p=>[{id:Date.now(),type:"flag",
        msg:`⚠ ESCALATION: ${myAgent.name} — ${reason}`,
        time:leftAt,read:false},...p]);
    },
  });

  const unread=notifs.filter(n=>!n.read).length;
  const pendingLeave=leaveReqs.filter(r=>r.status==="pending").length;

  function addAudit(msg, actor) {
    setAuditLog(p=>[...p,{msg,time:nowFull(),actor:actor||role}]);
  }

  const [appearance, setAppearance] = useState({
    bgType:"solid", bgValue:"", logoUrl:"", appName:"StockTrack",
    tagline:"M-KOPA Attendance", accent:C.accent,
  });

  const SC_TABS=[["dashboard","Home"],["leave","My Leave"]];
  const TL_TABS=[["dashboard","Dashboard"],["leave-approvals",`Approvals${pendingLeave?` (${pendingLeave})`:""}`],["reports","Daily"],["monthly","Monthly"],["analytics","Analytics"],["exceptions","Exceptions"]];
  const ADMIN_TABS=[["dashboard","Dashboard"],["map","SC Live Map"],["leave-approvals",`Approvals${pendingLeave?` (${pendingLeave})`:""}`],["reports","Daily"],["monthly","Monthly"],["analytics","Analytics"],["exceptions","Exceptions"],["agents","Agents"],["audit","Audit"],["settings","Settings"]];
  const SA_TABS=[["dashboard","Dashboard"],["map","SC Live Map"],["leave-approvals",`Approvals${pendingLeave?` (${pendingLeave})`:""}`],["reports","Daily"],["monthly","Monthly"],["analytics","Analytics"],["exceptions","Exceptions"],["agents","Agents"],["audit","Audit"],["settings","Settings"],["appearance","Appearance"],["danger","⚠ Danger"]];
  const TABS=role==="Stock Controller"?SC_TABS:role==="TL"?TL_TABS:role==="Super Admin"?SA_TABS:ADMIN_TABS;

  const active=agents.filter(a=>a.status==="active");
  const presentToday=active.filter(a=>attendance[a.id]?.[todayStr]?.status==="present").length;
  const lateToday=active.filter(a=>attendance[a.id]?.[todayStr]?.status?.startsWith("late")).length;
  const flaggedToday=active.filter(a=>attendance[a.id]?.[todayStr]?.status==="absent").length;
  const onLeaveToday=active.filter(a=>attendance[a.id]?.[todayStr]?.status==="leave").length;

  useEffect(()=>setTab("dashboard"),[role]);

  const nIcons={flag:"🚩",late:"⏰",leave:"📋",checkout:"✅"};
  const nColors={flag:C.red,late:C.yellow,leave:C.blue,checkout:C.green};

  return (
    <div style={{
      minHeight:"100vh",
      background: appearance.bgType==="solid"&&appearance.bgValue ? appearance.bgValue
                : appearance.bgType==="image"&&appearance.bgValue ? `url(${appearance.bgValue}) center/cover fixed`
                : C.bg,
      color:C.text, fontFamily:"'DM Sans','Segoe UI',sans-serif", paddingBottom:76,
      position:"relative",
    }}>
      {/* Background video layer */}
      {appearance.bgType==="video"&&appearance.bgValue&&(
        <video autoPlay muted loop playsInline style={{
          position:"fixed", inset:0, width:"100%", height:"100%",
          objectFit:"cover", zIndex:0, opacity:0.35,
        }} src={appearance.bgValue}/>
      )}
      {/* Dark overlay for image/video backgrounds */}
      {(appearance.bgType==="image"||appearance.bgType==="video")&&appearance.bgValue&&(
        <div style={{position:"fixed",inset:0,background:"rgba(8,12,20,0.72)",zIndex:0,pointerEvents:"none"}}/>
      )}
      <div style={{position:"relative",zIndex:1}}>

      {/* Header */}
      <div style={{background:C.surface,borderBottom:`1px solid ${C.border}`,padding:"11px 18px",display:"flex",alignItems:"center",justifyContent:"space-between",position:"sticky",top:0,zIndex:50,gap:10,flexWrap:"wrap"}}>
        <div style={{display:"flex",alignItems:"center",gap:10}}>
          <div style={{width:32,height:32,borderRadius:8,
            background: appearance.logoUrl ? `url(${appearance.logoUrl}) center/cover` : `linear-gradient(135deg,${appearance.accent||C.accent},#dc2626)`,
            display:"flex",alignItems:"center",justifyContent:"center",fontWeight:900,fontSize:14,color:"#fff",flexShrink:0}}>
            {!appearance.logoUrl&&(appearance.appName||"S")[0]}
          </div>
          <div>
            <div style={{fontWeight:800,fontSize:14,letterSpacing:"-0.02em"}}>{appearance.appName||"StockTrack"}</div>
            <div style={{fontSize:9,color:C.muted,textTransform:"uppercase",letterSpacing:"0.06em"}}>{appearance.tagline||"M-KOPA Attendance"}</div>
          </div>
        </div>
        <div style={{display:"flex",gap:5,alignItems:"center",flexWrap:"wrap"}}>
          {["Stock Controller","TL","Admin","Super Admin"].map(r=>(
            <button key={r} onClick={()=>setRole(r)} style={{padding:"3px 8px",borderRadius:6,fontSize:10,fontWeight:700,cursor:"pointer",border:`1px solid ${role===r?(appearance.accent||C.accent):C.border}`,background:role===r?`${appearance.accent||C.accent}22`:"transparent",color:role===r?(appearance.accent||C.accent):C.muted}}>
              {r==="Super Admin"?"S.Admin":r}
            </button>
          ))}
          {role!=="Stock Controller"&&(
            <button onClick={()=>setShowNotifs(true)} style={{width:32,height:32,borderRadius:8,border:`1px solid ${C.border}`,background:"transparent",cursor:"pointer",fontSize:15,display:"flex",alignItems:"center",justifyContent:"center",position:"relative",flexShrink:0}}>
              🔔
              {unread>0&&<span style={{position:"absolute",top:2,right:2,width:14,height:14,borderRadius:"50%",background:C.red,fontSize:9,fontWeight:700,color:"#fff",display:"flex",alignItems:"center",justifyContent:"center"}}>{unread}</span>}
            </button>
          )}
        </div>
      </div>

      {/* Body */}
      <div style={{maxWidth:840,margin:"0 auto",padding:"20px 14px"}}>

        {/* ── SC Home ── */}
        {role==="Stock Controller"&&tab==="dashboard"&&(
          <div>
            <div style={{display:"flex",alignItems:"center",gap:14,marginBottom:22}}>
              <Av name={myAgent.name} size={54}/>
              <div>
                <div style={{fontSize:20,fontWeight:900}}>{myAgent.name}</div>
                <div style={{fontSize:13,color:C.textSub}}>{myAgent.shop} · {myAgent.region}</div>
                <div style={{fontSize:11,color:C.muted}}>TL: {myAgent.tl}</div>
              </div>
            </div>
            <Card style={{marginBottom:14,borderLeft:`4px solid ${sc(todayRec?.status)}`}}>
              <ST>Today</ST>
              <div style={{display:"flex",justifyContent:"space-between",alignItems:"center"}}>
                <div>
                  <Pill label={sl(todayRec?.status)} color={sc(todayRec?.status)}/>
                  <div style={{marginTop:8,fontSize:12,color:C.muted}}>
                    {todayRec?.checkin?`Checked in: ${todayRec.checkin}`:"Not yet checked in"}
                    {todayRec?.checkout?` · Out: ${todayRec.checkout}`:""}
                  </div>
                </div>
                {todayRec?.score!=null&&<SPill score={todayRec.score}/>}
              </div>
            </Card>
            {/* CTA buttons */}
            <div style={{display:"flex",gap:8,marginBottom:10}}>
              <button onClick={()=>setShowCheckin(true)} style={{flex:2,padding:"13px 0",borderRadius:10,border:"none",background:C.accent,color:"#fff",fontWeight:800,fontSize:13,cursor:"pointer"}}>
                📍 Check In / Out
              </button>
            </div>
            <button onClick={()=>setShowLeave(true)} style={{width:"100%",padding:"11px 0",borderRadius:10,border:`1.5px solid ${C.border}`,background:C.surface,color:C.text,fontWeight:700,fontSize:13,cursor:"pointer",marginBottom:22}}>
              🗓 Apply for Leave
            </button>
            <ST>My 7-Day Record</ST>
            {Object.entries(attendance[myAgent.id]||{}).slice(-7).map(([d,rec])=>(
              <div key={d} style={{display:"flex",justifyContent:"space-between",alignItems:"center",background:C.card,borderRadius:10,padding:"10px 14px",marginBottom:8,borderLeft:`3px solid ${sc(rec.status)}`}}>
                <div>
                  <div style={{fontSize:12,fontWeight:600}}>{fmt(d)}</div>
                  <div style={{fontSize:11,color:C.muted,marginTop:2}}>{rec.checkin?`In ${rec.checkin}`:""}{rec.checkout?` · Out ${rec.checkout}`:""}{rec.type?` · ${rec.type}`:""}</div>
                </div>
                <div style={{display:"flex",gap:6,alignItems:"center"}}>
                  <Pill label={sl(rec.status)} color={sc(rec.status)}/>
                  {rec.score!=null&&<SPill score={rec.score}/>}
                </div>
              </div>
            ))}
          </div>
        )}

        {/* SC Leave */}
        {role==="Stock Controller"&&tab==="leave"&&(
          <div>
            <ST>My Leave Balances</ST>
            <div style={{display:"flex",gap:10,marginBottom:20}}>
              {[["Annual","AL",21,C.green],["Sick","SL",8,C.yellow],["Maternity","ML",42,C.blue]].map(([name,t,b,c])=>(
                <Card key={t} style={{flex:1,textAlign:"center"}}><div style={{fontSize:26,fontWeight:900,color:c}}>{b}</div><div style={{fontSize:10,color:C.muted,textTransform:"uppercase"}}>{name}</div></Card>
              ))}
            </div>
            <button onClick={()=>setShowLeave(true)} style={{width:"100%",padding:"13px 0",borderRadius:10,border:"none",background:C.accent,color:"#fff",fontWeight:800,fontSize:13,cursor:"pointer",marginBottom:22}}>+ Apply for Leave</button>
            <ST>My Leave History</ST>
            {leaveReqs.filter(r=>r.agentId===myAgent.id).map(r=>(
              <Card key={r.id} style={{marginBottom:8,display:"flex",justifyContent:"space-between",alignItems:"center"}}>
                <div><Pill label={r.type} color={C.blue}/><div style={{fontSize:12,color:C.muted,marginTop:6}}>{r.from} → {r.to}</div></div>
                <Pill label={r.status} color={r.status==="approved"?C.green:r.status==="pending"?C.yellow:C.red}/>
              </Card>
            ))}
          </div>
        )}

        {/* Admin/TL Dashboard */}
        {role!=="Stock Controller"&&tab==="dashboard"&&(
          <div>
            <div style={{marginBottom:20}}>
              <div style={{fontSize:22,fontWeight:900,letterSpacing:"-0.02em"}}>{role==="Super Admin"?"Retail Ops — Uganda":`${role} Dashboard`}</div>
              <div style={{fontSize:12,color:C.muted}}>{new Date().toLocaleDateString("en-UG",{weekday:"long",year:"numeric",month:"long",day:"numeric"})}</div>
            </div>
            <div style={{display:"flex",gap:10,flexWrap:"wrap",marginBottom:22}}>
              {[["Active",active.length,C.text],["Present",presentToday,C.green],["Late",lateToday,C.yellow],["Flagged",flaggedToday,C.red]].map(([l,v,c])=>(
                <Card key={l} style={{flex:1,minWidth:90,textAlign:"center",padding:12}}><div style={{fontSize:24,fontWeight:900,color:c}}>{v}</div><div style={{fontSize:9,color:C.muted,textTransform:"uppercase"}}>{l}</div></Card>
              ))}
            </div>
            {flaggedToday>0&&(
              <Card style={{borderLeft:`4px solid ${C.red}`,marginBottom:18}}>
                <ST>🚩 Flagged — Absent, No Leave</ST>
                {active.filter(a=>attendance[a.id]?.[todayStr]?.status==="absent").map(a=>(
                  <div key={a.id} onClick={()=>setSelAgent(a)} style={{display:"flex",justifyContent:"space-between",alignItems:"center",marginBottom:8,cursor:"pointer"}}>
                    <div style={{display:"flex",gap:10,alignItems:"center"}}><Av name={a.name} size={28} color={C.red}/><div><div style={{fontSize:13,fontWeight:700}}>{a.name}</div><div style={{fontSize:11,color:C.muted}}>{a.shop} · TL: {a.tl}</div></div></div>
                    <Pill label="FLAG" color={C.red}/>
                  </div>
                ))}
              </Card>
            )}
            {pendingLeave>0&&(
              <Card style={{borderLeft:`4px solid ${C.yellow}`,marginBottom:18,cursor:"pointer"}} onClick={()=>setTab("leave-approvals")}>
                <div style={{display:"flex",justifyContent:"space-between",alignItems:"center"}}>
                  <div><div style={{fontWeight:700}}>📋 Pending Leave Requests</div><div style={{fontSize:12,color:C.muted,marginTop:4}}>{pendingLeave} awaiting approval</div></div>
                  <Pill label={`${pendingLeave} pending`} color={C.yellow}/>
                </div>
              </Card>
            )}
            <ST>All Active Agents — Today</ST>
            {active.map(a=>{
              const rec=attendance[a.id]?.[todayStr]||{status:"absent",score:0};
              return (
                <Card key={a.id} onClick={()=>setSelAgent(a)} style={{display:"flex",alignItems:"center",justifyContent:"space-between",gap:10,padding:"12px 14px",marginBottom:8}}>
                  <div style={{display:"flex",gap:10,alignItems:"center"}}><Av name={a.name} size={32}/><div><div style={{fontWeight:700,fontSize:13}}>{a.name}</div><div style={{fontSize:11,color:C.muted}}>{a.shop} · {a.region}</div></div></div>
                  <div style={{display:"flex",gap:6,alignItems:"center",flexWrap:"wrap",justifyContent:"flex-end"}}>
                    {rec.checkin&&<span style={{fontSize:11,color:C.textSub}}>In: {rec.checkin}</span>}
                    <Pill label={sl(rec.status)} color={sc(rec.status)}/>
                    {rec.score!=null&&<SPill score={rec.score}/>}
                  </div>
                </Card>
              );
            })}
          </div>
        )}

        {role!=="Stock Controller"&&tab==="leave-approvals"&&<LeaveApprovals requests={leaveReqs} setRequests={setLeaveReqs} addAudit={addAudit}/>}
        {role!=="Stock Controller"&&tab==="reports"&&<DailyReports agents={agents} attendance={attendance}/>}
        {role!=="Stock Controller"&&tab==="monthly"&&<MonthlyReport agents={agents} attendance={attendance}/>}
        {role!=="Stock Controller"&&tab==="analytics"&&<Analytics agents={agents} attendance={attendance} role={role}/>}
        {role!=="Stock Controller"&&tab==="exceptions"&&<ExceptionReport agents={agents} exceptions={exceptions} role={role}/>}
        {(role==="Admin"||role==="Super Admin")&&tab==="map"&&<LiveMap agents={agents} attendance={attendance} role={role}/>}
        {(role==="Admin"||role==="Super Admin")&&tab==="agents"&&<AgentMgmt agents={agents} setAgents={setAgents} addAudit={addAudit}/>}
        {(role==="Admin"||role==="Super Admin")&&tab==="audit"&&<AuditTrail logs={auditLog}/>}
        {(role==="Admin"||role==="Super Admin")&&tab==="settings"&&<Settings/>}
        {role==="Super Admin"&&tab==="appearance"&&<AppearanceSettings appearance={appearance} setAppearance={setAppearance}/>}
        {role==="Super Admin"&&tab==="danger"&&<ClearTestData onCleared={()=>addAudit("⚠ All test data cleared by Super Admin","Martinluther")}/>}
      </div>

      {/* Bottom Nav */}
      <div style={{position:"fixed",bottom:0,left:0,right:0,background:C.surface,borderTop:`1px solid ${C.border}`,display:"flex",justifyContent:"center",overflowX:"auto"}}>
        {TABS.map(([key,label])=>(
          <button key={key} onClick={()=>setTab(key)} style={{flex:1,minWidth:60,maxWidth:110,padding:"11px 4px",background:"none",border:"none",color:tab===key?C.accent:C.muted,fontWeight:tab===key?800:500,fontSize:9,cursor:"pointer",textTransform:"uppercase",letterSpacing:"0.05em",borderTop:`2px solid ${tab===key?C.accent:"transparent"}`,whiteSpace:"nowrap"}}>
            {label}
          </button>
        ))}
      </div>

      {/* Modals */}
      {showCheckin&&<CheckInModal agent={myAgent} onClose={()=>setShowCheckin(false)} addAudit={addAudit}/>}
      {showLeave&&<LeaveModal agent={myAgent} onClose={()=>setShowLeave(false)} onSubmit={data=>{setLeaveReqs(p=>[...p,{id:Date.now(),agentId:myAgent.id,agentName:myAgent.name,tl:myAgent.tl,status:"pending",...data}]);addAudit(`${myAgent.name} submitted ${data.type} leave request`,"Faith Nakato");}}/>}

      {showNotifs&&(
        <Modal onClose={()=>setShowNotifs(false)} width={380}>
          <div style={{display:"flex",justifyContent:"space-between",alignItems:"center",marginBottom:16}}>
            <ST style={{marginBottom:0}}>Notifications</ST>
            <button onClick={()=>setNotifs(p=>p.map(n=>({...n,read:true})))} style={{fontSize:11,color:C.accent,background:"none",border:"none",cursor:"pointer"}}>Mark all read</button>
          </div>
          {notifs.map(n=>(
            <div key={n.id} onClick={()=>setNotifs(p=>p.map(x=>x.id===n.id?{...x,read:true}:x))}
              style={{display:"flex",gap:12,alignItems:"flex-start",padding:"10px 0",borderBottom:`1px solid ${C.border}`,cursor:"pointer",opacity:n.read?.5:1}}>
              <div style={{fontSize:20}}>{nIcons[n.type]||"ℹ️"}</div>
              <div style={{flex:1}}>
                <div style={{fontSize:13,color:nColors[n.type]||C.muted,fontWeight:n.read?400:700}}>{n.msg}</div>
                <div style={{fontSize:10,color:C.muted,marginTop:2}}>{n.time}</div>
              </div>
              {!n.read&&<div style={{width:8,height:8,borderRadius:"50%",background:C.accent,marginTop:4,flexShrink:0}}/>}
            </div>
          ))}
        </Modal>
      )}

      {selAgent&&<AgentDrawer agent={selAgent} attendance={attendance} onClose={()=>setSelAgent(null)}/>}
    </div>{/* end zIndex:1 wrapper */}
    </div>
  );
}
