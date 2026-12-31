export function sampleNotices({news=false,events=false}={}){
 const notices=["Cambio de sesión del taller (obligatorio)"];
 if(news===true)notices.push("Nueva publicación en Vida del Club");
 if(events===true)notices.push("Nueva actividad social");
 return notices;
}
