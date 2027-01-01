export function availableProfiles(grants){if(!Array.isArray(grants))return [];return grants.filter(g=>g&&typeof g.id==="string"&&g.id.length>0&&typeof g.role==="string"&&g.status==="approved"&&g.revoked!==true).map(({id,role,scope})=>({id,role,scope:scope??null}));}
export function selectProfile(grants,id){return availableProfiles(grants).find(g=>g.id===id)??null;}
