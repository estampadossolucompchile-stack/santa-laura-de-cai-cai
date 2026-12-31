import test from "node:test";
import assert from "node:assert/strict";
import {validateDecisions,canViewGuardian} from "../../talleres/demo/consent-rules.mjs";
test("rechaza decisiones incompletas o inválidas",()=>{assert.ok(validateDecisions([]));assert.ok(validateDecisions(["yes","no","no","no","no","no",""]));assert.ok(validateDecisions(Array(7).fill("invalid")));});
test("acepta rechazar todos los permisos",()=>assert.equal(validateDecisions(Array(7).fill("no")),null));
test("publicación exige captura institucional",()=>{assert.ok(validateDecisions(["yes","no","no","no","yes","no","no"]));assert.equal(validateDecisions(["yes","no","no","yes","yes","no","no"]),null);});
test("acceso requiere perfil y vínculo activos",()=>{assert.equal(canViewGuardian("guardian","approved",true),true);for(const role of ["user","admin","guardian"])for(const status of ["none","pending","approved","rejected","revoked"])for(const linked of [true,false])assert.equal(canViewGuardian(role,status,linked),role==="guardian"&&status==="approved"&&linked);});
