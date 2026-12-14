// ===================================================================
// Own: zzOWN.com - Own Fast. Work Faster.  | Ema: zzown.com@gmail.com
// Des: Fake Marketplace vehicle form
// Flo: pick the type > fields appear > Next > one group shows, the other loads on scroll > Publish records every value
// I/O: HTTP GET (browser) > HTML; record "cars|values"
// ===================================================================
pub const CARS = "<!DOCTYPE html><html><head><meta charset=\"utf-8\"><title>fixture</title></head><body><div role=\"combobox\" tabindex=\"0\" id=\"vt\" aria-label=\"Vehicle type\">Vehicle type</div><div id=\"pop\" role=\"listbox\" aria-label=\"choices\"></div><div id=\"form\" hidden>" ++
"<input type=\"file\" id=\"ph\" multiple><input type=\"text\" id=\"lo\" role=\"combobox\" aria-label=\"Location\" value=\"Old Place\">" ++
"<div role=\"combobox\" tabindex=\"0\" id=\"yr\" aria-label=\"Year\" data-o=\"2020|2019\">Year</div><input type=\"text\" id=\"mk\" aria-label=\"Make\"><input type=\"text\" id=\"md\" aria-label=\"Model\"><input type=\"text\" id=\"km\" aria-label=\"Mileage\"><input type=\"text\" id=\"pr\" aria-label=\"Price\">" ++
"<div role=\"combobox\" tabindex=\"0\" id=\"bd\" aria-label=\"Body style\" data-o=\"SUV|Sedan\">Body style</div><div role=\"combobox\" tabindex=\"0\" id=\"cd\" aria-label=\"Vehicle condition\" data-o=\"Excellent|Very good|Good\">Vehicle condition</div><div role=\"combobox\" tabindex=\"0\" id=\"fu\" aria-label=\"Fuel type\" data-o=\"Plug-in hybrid|Hybrid|Gasoline\">Fuel type</div><div role=\"combobox\" tabindex=\"0\" id=\"tr\" aria-label=\"Transmission\" data-o=\"Manual transmission|Automatic transmission\">Transmission</div>" ++
"<textarea id=\"ds\" aria-label=\"Description\"></textarea><div role=\"button\" tabindex=\"0\" id=\"nx\" aria-label=\"Next\">Next</div></div><div id=\"more\" style=\"height:3000px\" hidden><label><input type=\"checkbox\" id=\"c1\" aria-label=\"Club A\">Club A</label><span id=\"late\"></span><div role=\"button\" tabindex=\"0\" id=\"go\" aria-label=\"Publish\">Publish</div></div>" ++
"<script>function rec(k,t){fetch('/_rec?k='+k+'&t='+encodeURIComponent(t))}function $(i){return document.getElementById(i)}" ++
"function menu(box,list){$('pop').innerHTML='';list.forEach(function(v){var o=document.createElement('div');o.setAttribute('role','option');o.tabIndex=0;o.textContent=v;o.onclick=function(){box.textContent=v;box.dataset.v=v;$('pop').innerHTML='';if(box.id=='vt')$('form').hidden=false};$('pop').appendChild(o)})}" ++
"$('vt').onclick=function(){menu($('vt'),['Motorcycle','Car/Truck'])};document.querySelectorAll('[data-o]').forEach(function(b){b.onclick=function(){menu(b,b.dataset.o.split('|'))}});" ++
"$('lo').oninput=function(){var v=$('lo').value;$('pop').innerHTML='';if(!v)return;var o=document.createElement('div');o.setAttribute('role','option');o.textContent=v+', Vietnam';o.onclick=function(){$('lo').value=o.textContent;$('pop').innerHTML=''};$('pop').appendChild(o)};" ++
"$('nx').onclick=function(){$('form').hidden=true;$('more').hidden=false;rec('next','ok')};addEventListener('wheel',function(){if(!$('more').hidden&&!$('c2'))$('late').innerHTML='<label><input type=\"checkbox\" id=\"c2\" aria-label=\"Club B\">Club B</label>'});" ++
"$('go').onclick=function(){var v=function(i){return $(i).value||$(i).dataset.v||''};rec('cars',['yr','mk','md','km','pr','bd','cd','fu','tr','lo','ds'].map(v).join('|')+'|'+$('ph').files.length+'|'+$('c1').checked+'|'+($('c2')?$('c2').checked:'-'));var h=document.createElement('h2');h.textContent='Your listing is live';document.body.appendChild(h)};</script></body></html>";
// =======================___THIS_IS_THE_END___=======================
// ==============___HOLD_YOUR_BREATH_AND_COUNT_TO_TEN___==============
