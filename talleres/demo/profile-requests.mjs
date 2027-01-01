import {nextRoleStatus} from "./role-rules.mjs";
const roles=["Socio","Jugadora","Apoderado"];
export function requestProfile(grants,role,scope,id){if(!Array.isArray(grants)||!roles.includes(role)||typeof scope!=="string"||!scope.trim()||typeof id!=="string"||!id||grants.some(g=>g.id===id||g.role===role&&g.scope===scope&&!g.revoked&&["pending","approved"].includes(g.status)))return null;return {id,role,scope,status:"pending"};}
export function reviewProfile(grants,id,action,actor){const grant=grants.find(g=>g.id===id);if(!grant||grant.revoked)return null;const status=nextRoleStatus(grant.status,action,actor);if(!status||action==="request")return null;return grants.map(g=>g.id===id?{...g,status,revoked:status==="revoked"}:g);}
