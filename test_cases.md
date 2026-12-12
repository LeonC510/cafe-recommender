# Test cases

These are the 5 cases we're using to show the system works. For each one I wrote down the answers to give and which cafes should come back (nearest first), worked out by hand from cafe_facts.pl.

The cases themselves are in test_cases.pl. To run them: `swipl test_cases.pl`. It answers the questions for you and prints every question the system asked, what it recommended and whether it matched (`swipl test_cases.pl > test_results.txt` saves it for the report). It only works once find_cafe/1 is written.

## Case 1: Wi-Fi requirement and walking-only travel limit

Monday class from 2pm to 3:30 pm, up to 20 minutes, walking only, needs the cafe's Wi-Fi, no outlet, just me, just a drink.

Should get 5 cafes: Feltin del Bajo (8 min), Tostado Puerto Madero (14), La Poesía (17), Punto Café San Telmo (17), Sorbo (18).

7 cafes are within a 20 minute walk, but Nica Distrito and Postres Balcarce have bad Wi-Fi so they're out. Casa Telma is only 14 min by bus but 22 walking, so it shouldn't show up. It also shouldn't ask about vegan since it's just a drink.


## Case 2: Cafes closed on the class day

Sunday from 10am to 11:30 am, up to 45 minutes, public transport is fine, needs Wi-Fi, no outlet, 2 people, a snack, not vegan.

Should get 9 cafes: Casa Telma (14 min by bus), Tostado (14 walking), La Poesía (17), Manifiesto (22 by bus), Bicho (28), Cuervo (30), Rita (36), Moshu (40), Casa Dingo (41).

This one is mostly about the day. Feltin and both Punto Cafés are closed on Sundays, and Sorbo doesn't open till 2pm. If you give the exact same answers but say Monday, you get 12 cafes instead, including Feltin and the Puntos.


## Case 3: Group size, food type, vegan options and outlets together

Wednesday 9am to 11am, up to 30 minutes, bus is ok, needs Wi-Fi, needs an outlet, 5 people, full meal, vegan.

Should only get Tostado Puerto Madero (14 min walking).

Only 4 places fit 5 people: Tostado, Nica Distrito, La Poesía and Moshu. Moshu is 40 min away, Nica's Wi-Fi is bad and La Poesía doesn't do vegan, so Tostado is the only one left.


## Case 4: Cafe has to stay open until class ends

Same as case 1, but the class is 7pm to 9:30 pm.

Should only get La Poesía (17 min walking, open till midnight).

Feltin and Tostado are open at 7 but close at 9, so they'd kick you out mid class. This checks that the system looks at when class ends and not just when it starts.


## Case 5: No cafes match

Monday 6am to 7am, no travel limit, bus is ok, using my own hotspot, no outlet, just me, just a drink.

Should get no cafes, and the system should say nothing matches.

Everything else is as easy as it gets here (any travel time, no Wi-Fi or outlet needed, one person, just a drink), but the earliest any cafe opens on a Monday is 7am. Since the cafe has to be open for the whole class, nothing works. This checks the system can handle a request it can't fill.
