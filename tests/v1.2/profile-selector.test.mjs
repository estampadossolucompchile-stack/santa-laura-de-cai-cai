import test from "node:test";import assert from "node:assert/strict";import {availableProfiles,selectProfile} from "../../talleres/demo/profile-selector.mjs";
const grants=[{id:"1",role:"socio",status:"approved"},{id:"2",role:"jugador",scope:"femenino",status:"approved"},{id:"3",role:"apoderado",status:"pending"},{id:"4",role:"director",status:"approved",revoked:true}];
test("solo perfiles aprobados y vigentes",()=>assert.deepEqual(availableProfiles(grants).map(g=>g.id),["1","2"]));
test("selección conserva alcance y rechaza perfiles no disponibles",()=>{assert.equal(selectProfile(grants,"2").scope,"femenino");assert.equal(selectProfile(grants,"3"),null);assert.equal(selectProfile(grants,"4"),null);assert.equal(selectProfile(grants,"5"),null);});
test("revocación independiente",()=>{const changed=grants.map(g=>g.id==="2"?{...g,revoked:true}:g);assert.equal(selectProfile(changed,"2"),null);assert.equal(selectProfile(changed,"1").role,"socio");});
