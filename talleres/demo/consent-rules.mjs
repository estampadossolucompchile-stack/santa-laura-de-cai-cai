export const purposes=Object.freeze(["Participación","Seguimiento pedagógico","Fotografías privadas","Captura institucional","Sitio web","Facebook","Instagram"]);
export function validateDecisions(values){
 if(!Array.isArray(values)||values.length!==purposes.length||values.some(v=>!["yes","no"].includes(v)))return "Selecciona Sí o No en cada autorización antes de confirmar.";
 if(values.slice(4).includes("yes")&&values[3]!=="yes")return "Para autorizar publicaciones, primero autoriza captura institucional.";
 return null;
}
export function canViewGuardian(role,status,linked){return role==="guardian"&&status==="approved"&&linked===true;}
