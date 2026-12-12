:- encoding(utf8).

% List of all cafes, in format cafe(Id).
cafe(feltin_del_bajo).
cafe(tostado_puerto_madero).
cafe(punto_cafe_san_telmo).
cafe(nica_distrito).
cafe(casa_telma).
cafe(manifiesto_retiro).
cafe(punto_cafe_microcentro).
cafe(postres_balcarce).
cafe(la_poesia).
cafe(sorbo_cafe).
cafe(bicho_recoleta).
cafe(cuervo_cafe).
cafe(rita_sinclair).
cafe(moshu_treehouse).
cafe(casa_dingo).

% Name of cafe, in format name(Id, Name).
name(feltin_del_bajo, "Feltin del Bajo").
name(tostado_puerto_madero, "Tostado - Puerto Madero").
name(punto_cafe_san_telmo, "Punto Café - San Telmo").
name(nica_distrito, "Nica Distrito - Bolívar 347").
name(casa_telma, "Casa Telma").
name(manifiesto_retiro, "Manifiesto (Retiro)").
name(punto_cafe_microcentro, "Punto Café - Microcentro").
name(postres_balcarce, "Postres Balcarce - Café Pasaje 312").
name(la_poesia, "La Poesía").
name(sorbo_cafe, "Sorbo Café BA").
name(bicho_recoleta, "Bicho Café de Especialidad").
name(cuervo_cafe, "Cuervo Café").
name(rita_sinclair, "Rita Specialty Coffee Sinclair").
name(moshu_treehouse, "Moshu Treehouse").
name(casa_dingo, "Casa Dingo").

% Neighborhood of cafe, in format neighborhood(Id, NeighborhoodName).
neighborhood(feltin_del_bajo, "Puerto Madero").
neighborhood(tostado_puerto_madero, "Puerto Madero").
neighborhood(punto_cafe_san_telmo, "San Telmo").
neighborhood(nica_distrito, "Monserrat").
neighborhood(casa_telma, "San Telmo").
neighborhood(manifiesto_retiro, "Retiro").
neighborhood(punto_cafe_microcentro, "Retiro").
neighborhood(postres_balcarce, "San Telmo").
neighborhood(la_poesia, "San Telmo").
neighborhood(sorbo_cafe, "San Telmo").
neighborhood(bicho_recoleta, "Recoleta").
neighborhood(cuervo_cafe, "Recoleta").
neighborhood(rita_sinclair, "Palermo").
neighborhood(moshu_treehouse, "Palermo").
neighborhood(casa_dingo, "Palermo").

% Address of cafe, in format address(Id, Address).
address(feltin_del_bajo, "Av. Ing. Huergo 555").
address(tostado_puerto_madero, "Olga Cossettini 1152").
address(punto_cafe_san_telmo, "Perú 602").
address(nica_distrito, "Bolívar 347").
address(casa_telma, "Av. Carlos Calvo 498").
address(manifiesto_retiro, "Marcelo Torcuato de Alvear 790").
address(punto_cafe_microcentro, "Carlos Pellegrini 999").
address(postres_balcarce, "San Lorenzo 312").
address(la_poesia, "Chile 502").
address(sorbo_cafe, "México 620").
address(bicho_recoleta, "Agüero 2039").
address(cuervo_cafe, "Azcuénaga 1505").
address(rita_sinclair, "Sinclair 3096").
address(moshu_treehouse, "Guatemala 4570").
address(casa_dingo, "Armenia 1908").

% Travel time to cafe, in format travel_time(Id, TransportMode, Time).
% TransportMode can be either 'walk' or 'transit'.
% Time is in minutes.
travel_time(feltin_del_bajo, walk, 8).
travel_time(feltin_del_bajo, transit, 8).
travel_time(tostado_puerto_madero, walk, 14).
travel_time(tostado_puerto_madero, transit, 14).
travel_time(punto_cafe_san_telmo, walk, 17).
travel_time(punto_cafe_san_telmo, transit, 17).
travel_time(nica_distrito, walk, 15).
travel_time(nica_distrito, transit, 15).
travel_time(casa_telma, walk, 22).
travel_time(casa_telma, transit, 14).
travel_time(manifiesto_retiro, walk, 40).
travel_time(manifiesto_retiro, transit, 22).
travel_time(punto_cafe_microcentro, walk, 45).
travel_time(punto_cafe_microcentro, transit, 22).
travel_time(postres_balcarce, walk, 14).
travel_time(postres_balcarce, transit, 14).
travel_time(la_poesia, walk, 17).
travel_time(la_poesia, transit, 17).
travel_time(sorbo_cafe, walk, 18).
travel_time(sorbo_cafe, transit, 18).
travel_time(bicho_recoleta, walk, 79).
travel_time(bicho_recoleta, transit, 28).
travel_time(cuervo_cafe, walk, 72).
travel_time(cuervo_cafe, transit, 30).
travel_time(rita_sinclair, walk, 113).
travel_time(rita_sinclair, transit, 36).
travel_time(moshu_treehouse, walk, 99).
travel_time(moshu_treehouse, transit, 40).
travel_time(casa_dingo, walk, 101).
travel_time(casa_dingo, transit, 41).

% Wifi reliability of cafe, in format wifi(Id, Availability).
wifi(feltin_del_bajo, reliable).
wifi(tostado_puerto_madero, reliable).
wifi(punto_cafe_san_telmo, reliable).
wifi(nica_distrito, unreliable).
wifi(casa_telma, reliable).
wifi(manifiesto_retiro, reliable).
wifi(punto_cafe_microcentro, reliable).
wifi(postres_balcarce, unreliable).
wifi(la_poesia, reliable).
wifi(sorbo_cafe, reliable).
wifi(bicho_recoleta, reliable).
wifi(cuervo_cafe, reliable).
wifi(rita_sinclair, reliable).
wifi(moshu_treehouse, reliable).
wifi(casa_dingo, reliable).

% Outlet availability of cafe, in format outlet(Id, Availability).
% Outlet availability can be either 'no', 'few', or 'yes'.
outlet(feltin_del_bajo, few).
outlet(tostado_puerto_madero, yes).
outlet(punto_cafe_san_telmo, few).
outlet(nica_distrito, few).
outlet(casa_telma, few).
outlet(manifiesto_retiro, few).
outlet(punto_cafe_microcentro, few).
outlet(postres_balcarce, no).
outlet(la_poesia, few).
outlet(sorbo_cafe, few).
outlet(bicho_recoleta, few).
outlet(cuervo_cafe, few).
outlet(rita_sinclair, few).
outlet(moshu_treehouse, few).
outlet(casa_dingo, few).

% Maximum group size cafe can accomodate, in format max_group(Id, Size).
max_group(feltin_del_bajo, 4).
max_group(tostado_puerto_madero, 6).
max_group(punto_cafe_san_telmo, 4).
max_group(nica_distrito, 6).
max_group(casa_telma, 4).
max_group(manifiesto_retiro, 4).
max_group(punto_cafe_microcentro, 4).
max_group(postres_balcarce, 4).
max_group(la_poesia, 8).
max_group(sorbo_cafe, 4).
max_group(bicho_recoleta, 4).
max_group(cuervo_cafe, 4).
max_group(rita_sinclair, 4).
max_group(moshu_treehouse, 6).
max_group(casa_dingo, 4).

% Food type availability, in format food(Id, Type).
% Type can be either 0 (drinks), 1 (snacks), or 2 (meal), where a higher type implies that the lower types are available as well.
food(feltin_del_bajo, 2).
food(tostado_puerto_madero, 2).
food(punto_cafe_san_telmo, 1).
food(nica_distrito, 2).
food(casa_telma, 2).
food(manifiesto_retiro, 2).
food(punto_cafe_microcentro, 1).
food(postres_balcarce, 1).
food(la_poesia, 2).
food(sorbo_cafe, 1).
food(bicho_recoleta, 1).
food(cuervo_cafe, 2).
food(rita_sinclair, 1).
food(moshu_treehouse, 2).
food(casa_dingo, 2).

% Vegan food/drink availability, in format vegan(Id, Availability).
vegan(feltin_del_bajo, no).
vegan(tostado_puerto_madero, yes).
vegan(punto_cafe_san_telmo, yes).
vegan(nica_distrito, no).
vegan(casa_telma, no).
vegan(manifiesto_retiro, no).
vegan(punto_cafe_microcentro, yes).
vegan(postres_balcarce, no).
vegan(la_poesia, no).
vegan(sorbo_cafe, no).
vegan(bicho_recoleta, yes).
vegan(cuervo_cafe, yes).
vegan(rita_sinclair, no).
vegan(moshu_treehouse, no).
vegan(casa_dingo, no).

% Opening hours of cafe, in format opening_hours(Id, Day, OpenTime, CloseTime).
% Day is day of the week, in 3-letter format; e.g., "mon"
% OpenTime and CloseTime are in number of minutes after midnight; e.g., 420 for 7 a.m.
opening_hours(feltin_del_bajo, mon, 420, 1260).
opening_hours(feltin_del_bajo, tue, 420, 1260).
opening_hours(feltin_del_bajo, wed, 420, 1260).
opening_hours(feltin_del_bajo, thu, 420, 1260).
opening_hours(feltin_del_bajo, fri, 420, 1260).
opening_hours(feltin_del_bajo, sat, 480, 1260).
opening_hours(tostado_puerto_madero, mon, 420, 1260).
opening_hours(tostado_puerto_madero, tue, 420, 1260).
opening_hours(tostado_puerto_madero, wed, 420, 1260).
opening_hours(tostado_puerto_madero, thu, 420, 1260).
opening_hours(tostado_puerto_madero, fri, 420, 1260).
opening_hours(tostado_puerto_madero, sat, 420, 1260).
opening_hours(tostado_puerto_madero, sun, 420, 1260).
opening_hours(punto_cafe_san_telmo, mon, 480, 1200).
opening_hours(punto_cafe_san_telmo, tue, 480, 1200).
opening_hours(punto_cafe_san_telmo, wed, 480, 1200).
opening_hours(punto_cafe_san_telmo, thu, 480, 1200).
opening_hours(punto_cafe_san_telmo, fri, 480, 1200).
opening_hours(punto_cafe_san_telmo, sat, 480, 1200).
opening_hours(nica_distrito, mon, 480, 1140).
opening_hours(nica_distrito, tue, 480, 1140).
opening_hours(nica_distrito, wed, 480, 1140).
opening_hours(nica_distrito, thu, 480, 1140).
opening_hours(nica_distrito, fri, 480, 1140).
opening_hours(nica_distrito, sun, 600, 1080).
opening_hours(casa_telma, mon, 480, 1200).
opening_hours(casa_telma, tue, 480, 1200).
opening_hours(casa_telma, wed, 480, 1200).
opening_hours(casa_telma, thu, 480, 1200).
opening_hours(casa_telma, fri, 480, 1260).
opening_hours(casa_telma, sat, 480, 1260).
opening_hours(casa_telma, sun, 480, 1260).
opening_hours(manifiesto_retiro, mon, 480, 1170).
opening_hours(manifiesto_retiro, tue, 480, 1170).
opening_hours(manifiesto_retiro, wed, 480, 1170).
opening_hours(manifiesto_retiro, thu, 480, 1170).
opening_hours(manifiesto_retiro, fri, 480, 1170).
opening_hours(manifiesto_retiro, sat, 540, 960).
opening_hours(manifiesto_retiro, sun, 540, 960).
opening_hours(punto_cafe_microcentro, mon, 480, 1200).
opening_hours(punto_cafe_microcentro, tue, 480, 1200).
opening_hours(punto_cafe_microcentro, wed, 480, 1200).
opening_hours(punto_cafe_microcentro, thu, 480, 1200).
opening_hours(punto_cafe_microcentro, fri, 480, 1200).
opening_hours(punto_cafe_microcentro, sat, 480, 1200).
opening_hours(postres_balcarce, mon, 420, 1140).
opening_hours(postres_balcarce, tue, 420, 1140).
opening_hours(postres_balcarce, wed, 420, 1140).
opening_hours(postres_balcarce, thu, 420, 1140).
opening_hours(postres_balcarce, fri, 420, 1140).
opening_hours(postres_balcarce, sat, 600, 1230).
opening_hours(postres_balcarce, sun, 420, 1140).
opening_hours(la_poesia, mon, 480, 1440).
opening_hours(la_poesia, tue, 480, 1440).
opening_hours(la_poesia, wed, 480, 1440).
opening_hours(la_poesia, thu, 480, 1440).
opening_hours(la_poesia, fri, 480, 1440).
opening_hours(la_poesia, sat, 480, 1440).
opening_hours(la_poesia, sun, 480, 1440).
opening_hours(sorbo_cafe, mon, 480, 1230).
opening_hours(sorbo_cafe, tue, 480, 1230).
opening_hours(sorbo_cafe, wed, 480, 1230).
opening_hours(sorbo_cafe, thu, 480, 1230).
opening_hours(sorbo_cafe, fri, 480, 1230).
opening_hours(sorbo_cafe, sat, 540, 1260).
opening_hours(sorbo_cafe, sun, 840, 1230).
opening_hours(bicho_recoleta, mon, 510, 1230).
opening_hours(bicho_recoleta, tue, 510, 1230).
opening_hours(bicho_recoleta, wed, 510, 1230).
opening_hours(bicho_recoleta, thu, 510, 1230).
opening_hours(bicho_recoleta, fri, 510, 1230).
opening_hours(bicho_recoleta, sat, 510, 1230).
opening_hours(bicho_recoleta, sun, 510, 1230).
opening_hours(cuervo_cafe, tue, 480, 1200).
opening_hours(cuervo_cafe, wed, 480, 1200).
opening_hours(cuervo_cafe, thu, 480, 1200).
opening_hours(cuervo_cafe, fri, 480, 1200).
opening_hours(cuervo_cafe, sat, 480, 1200).
opening_hours(cuervo_cafe, sun, 480, 1200).
opening_hours(rita_sinclair, mon, 480, 1230).
opening_hours(rita_sinclair, tue, 480, 1230).
opening_hours(rita_sinclair, wed, 480, 1230).
opening_hours(rita_sinclair, thu, 480, 1230).
opening_hours(rita_sinclair, fri, 480, 1230).
opening_hours(rita_sinclair, sat, 480, 1230).
opening_hours(rita_sinclair, sun, 480, 1230).
opening_hours(moshu_treehouse, mon, 480, 1260).
opening_hours(moshu_treehouse, tue, 480, 1260).
opening_hours(moshu_treehouse, wed, 480, 1260).
opening_hours(moshu_treehouse, thu, 480, 1260).
opening_hours(moshu_treehouse, fri, 480, 1260).
opening_hours(moshu_treehouse, sat, 480, 1260).
opening_hours(moshu_treehouse, sun, 480, 1260).
opening_hours(casa_dingo, mon, 480, 1200).
opening_hours(casa_dingo, tue, 480, 1200).
opening_hours(casa_dingo, wed, 480, 1200).
opening_hours(casa_dingo, thu, 480, 1200).
opening_hours(casa_dingo, fri, 480, 1200).
opening_hours(casa_dingo, sat, 540, 1200).
opening_hours(casa_dingo, sun, 540, 1200).