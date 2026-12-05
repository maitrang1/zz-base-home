// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Fake Zalo-like pages for tests: data layer, no layer, lock dialog, QR page
// Flo: constant html strings > loaded by te-mock-page
// I/O: none > html text
// ===================================================================
const HEAD = "<!doctype html><meta charset=utf-8><title>mock</title><body><script>";
const DATA = "var D={A:[{msgId:'1001',sendDttm:'1000000000001',msgType:1,message:'hello',fromUid:'77',toUid:'A'},{msgId:'1002',sendDttm:'1000000000002',msgType:1,message:'mine',fromUid:'0',toUid:'A'},{msgId:'1003',sendDttm:'1000000000003',msgType:2,message:{title:'cap',oriUrl:'https://cdn.example/p.jpg',normalUrl:'https://cdn.example/p-n.jpg',thumbUrl:'https://cdn.example/p-t.jpg',params:'{\"fileName\":\"p.jpg\",\"fileSize\":321}'},fromUid:'77',toUid:'A',quote:{globalMsgId:'1001'}}],g9:[{msgId:'2001',sendDttm:'1000000000004',msgType:1,message:'group hi',fromUid:'88',toUid:'g9'},{msgId:'2002',sendDttm:'1000000000005',msgType:1,message:'second',fromUid:'0',toUid:'g9'}]};";
const LAYER = "var cm={getAllConvSync:function(){return Object.keys(D).map(function(k){return {userId:k,isGroup:k.charAt(0)==='g',numMsg:D[k].length}})}};var msgs={getOldestValidMessage:function(){},getLastMessageFrom:async function(c,mid,dt,cnt,inc){var all=D[c]||[];var ok=all.filter(function(m){return Number(m.sendDttm)<Number(dt)||(Number(m.sendDttm)===Number(dt)&&String(m.msgId)<String(mid))});return ok.slice(Math.max(0,ok.length-cnt))}};var names={getDName:function(u){return 'N'+u},getAliasName:function(){},getProfileByIdFromCache:function(){}};var mods={1:{exports:{default:msgs}},2:{exports:{a:names}},3:{exports:{}}};Object.defineProperty(mods[3].exports,'ConvInfoDataManager',{get:function(){return cm}});window.webpackJsonp={push:function(a){a[1][a[0][0]]({},{},{c:mods})}};window.addMsg=function(c,id,t,txt,from){(D[c]=D[c]||[]).push({msgId:id,sendDttm:String(t),msgType:1,message:txt,fromUid:from,toUid:c})};window.recall=function(c,id){D[c].forEach(function(m){if(m.msgId===id){m.msgType=20;m.message=''}})};";
pub const full = HEAD ++ DATA ++ LAYER ++ "</script>";
pub const nolayer = "<!doctype html><meta charset=utf-8><title>mock</title><body><p>nothing here</p>";
pub const nomsgs = HEAD ++ "var names={getDName:function(u){return u},getAliasName:function(){},getProfileByIdFromCache:function(){}};window.webpackJsonp={push:function(a){a[1][a[0][0]]({},{},{c:{2:{exports:{a:names}}}})}};</script>";
pub const lockd = "<!doctype html><meta charset=utf-8><title>mock</title><body><div role=dialog>Tài khoản của bạn đã bị khóa tạm thời</div>";
pub const qrpg = "<!doctype html><meta charset=utf-8><title>login</title><body><div class=qrcode>QR</div><p>Quét mã QR bằng ứng dụng Zalo</p>";
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
