# Documentație Sistem Expert – Validarea Menținerii Vitezei de Croazieră (Cruise Control)

### Stoica Mihai-Nicusor, Tuchila Adi-Bogdan, grupa 30643

repository: https://github.com/KOTerra/utcn-CruiseControl-ExpertSystem

## 1. Domeniul aplicației și limitele sale

Aplicația implementează un **sistem expert de tip Cruise Control** în CLIPS, având rolul de a valida, cadru cu cadru, dacă un automobil autonom își poate menține în siguranță și în mod legal viteza actuală de croazieră. Deciziile sunt deduse din reguli de circulație și reguli de conduită preventivă. 
Sistemul emite exclusiv o decizie binară de validare (nu controlează direct pedala de accelerație/frână) și lucrează pe baza unor senzori simbolici fără zgomot senzorial.

---

## 2. Descrierea scenariilor de test

Proiectul conține **6 scenarii**:

1. **Scenariul 1 – Drum național → Autostradă:** croazieră pe DN (90 km/h), blocarea cererilor peste limita GPS (110 la 90 km/h, 90 la 70 km/h), încadrare pe banda de accelerare cu trafic în banda țintă, accelerare permisă pe autostradă (90 → 130 km/h), blocarea cererii de 140 km/h, apropiere de lucrări pe autostradă (130 → 100 km/h) și ieșire înapoi pe DN.

   ![Grafic decizii Scenariul 1](./charts/scene01.png)

2. **Scenariul 2 – Sensuri giratorii:** apropiere de două sensuri giratorii, coadă de vehicule la intrare, acordare de prioritate vehiculelor aflate în sens (`roundabout_left`: mașină, dubă, biciclist, autobuz), parcurgere (`current`) și precauție la trecerile de pietoni de după ieșire (inclusiv pieton în așteptare).

   ![Grafic decizii Scenariul 2](./charts/scene02.png)

3. **Scenariul 3 – Ploaie, carosabil alunecos și rampe/pante:** tranziție meteo (senin → ploaie ușoară/moderată/torențială), vizibilitate scăzută în ploaie (`<= 120 m`), carosabil ud/alunecos, bălți (`standing_water`), rampe/pante ude (`>= 4%`) și uscate abrupte (`>= 6%`).

   ![Grafic decizii Scenariul 3](./charts/scene03.png)

4. **Scenariul 4 – Trafic din față și vehicule prioritare:** apropiere de camion mai lent (`slower_lead_vehicle`), frânare bruscă în față (`brake_lights = on`), tăiere de față din stânga/dreapta (`lane_change = into_ego_lane`), distanță nesigură de urmărire, mașină de poliție fără semnale (test negativ) și ambulanță cu semnale active (`emergency_signals = on`).

   ![Grafic decizii Scenariul 4](./charts/scene04.png)

5. **Scenariul 5 – Trafic urban și zona scoala:** semafor galben/roșu/verde, trecere de pietoni cu pieton (`waiting`/`crossing` vs. `walking_away`), indicatoare `STOP` și `yield`, intersecție nedirijată, intrare și ieșire dintr-o zonă de școală cu limită de 30 km/h memorată persistent prin fluent.

   ![Grafic decizii Scenariul 5](./charts/scene05.png)

6. **Scenariul 6 – Ceață densă, curbe, cale ferată și lucrări:** ceață densă (`visibility <= 100 m`), curbă strânsă (`sharp_curve`), trecere la nivel cu calea ferată (viteză de apropiere, semnal roșu, barieră închisă) și zonă de lucrări cu limite descrescătoare în trepte (90 → 70 → 50 km/h).

   ![Grafic decizii Scenariul 6](./charts/scene06.png)

---

## 3. Senzori, percepții și bază legală

### 3.1 Senzori utilizați și performanțe

| Senzor / Sursă | Percepții generate în cod | Rol | Timp execuție | Precizie / Referință |
|---|---|---|---|---|
| **CAN-bus / Odometru & HMI** | `ego_vehicle` (`speed`, `requested_speed`) | Citirea vitezei curente și a vitezei cerute de șofer în Cruise Control | `< 1 ms` | `±0.5 km/h` (ISO 11898) |
| **GPS (RTK/PPP) + Hărți HD** (OSM / HERE Maps API) | `gps` (`road_type`, `speed_limit`), `road_elem` (`roundabout`, `intersection`, `sharp_curve`, `highway_entry/exit`, `railway_crossing`) | Localizare, tip drum, limită legală, geometrie drum | `5–50 ms` | `< 0.5 m` (RTK), >98% map-matching [3] |
| **Cameră frontală + Clasificator DL** (YOLOv8 / CNN / VLM *Dolphins*) | `traffic_sign`, `traffic_light`, `pedestrian`, `vehicle` (`has_type`, `brake_lights`, `lane_change`), `road_elem` (`crosswalk`, `roadworks`, `standing_water`, `barrier`, `signal`) | Recunoaștere semne, semafoare, pietoni, stopuri frână, elemente drum | `15–45 ms` (CNN/YOLO) | `95–99%` GTSRB/COCO [1, 2, 4] |
| **Radar frontal 77 GHz + LiDAR** | `vehicle` (`rel_dist`, `speed`, `rel_pos`), `road_elem`/`pedestrian` (`rel_dist`) | Distanță relativă și viteză (efect Doppler) față de obiectele din față | `< 5–20 ms` | `±0.1 m`, `±0.5 km/h` [3] |
| **Radar lateral / Senzori unghi mort** | `vehicle` (`rel_pos`: `left`, `right`, `rear_left`, `roundabout_left`, `lane_change`) | Monitorizare benzi adiacente la încadrare, *cut-in* și sens giratoriu | `< 5 ms` | `±0.2 m`, >97% detecție [3] |
| **IMU / Giroscop + Accelerometru** | `road` (`slope_type`, `slope_percent`) | Estimarea înclinației longitudinale (rampă/pantă în %) | `< 1 ms` | `±0.2°` (~0.35% pantă) [3] |
| **Senzor optic ploaie + Cameră/ESP (estimare aderență)** | `weather` (`has_type`, `intensity`, `visibility`), `road` (`surface`) | Detecție ploaie, ceață, vizibilitate și suprafață udă/alunecoasă | `10–30 ms` | `~90–95%` clasificare meteo/aderență [4] |
| **Microfoane externe + Detecție optică girofar** | `vehicle` (`ambulance`, `police`, `emergency_signals`) | Identificarea vehiculelor cu regim prioritar (sirenă + girofar) | `15–40 ms` | `~94–97%` clasificare audio-vizuală [5] |

*(Pentru scenarii complexe multimodale, percepțiile vizuale pot fi extrase și cu un model VLM specializat pe condus autonom precum **Dolphins** [1].)*

### 3.2 Catalogul percepțiilor (`ag_percept`)

Fiecare cadru conține fapte `(ag_percept (percept_pobj <obj>) (percept_pname <prop>) (percept_pval <val>))`, legate de evenimentul curent `ev` (`isa = event`) prin `(percept_pname partof) (percept_pval ev)`:

| Obiect (`isa`) | `percept_pobj` (ex.) | Sloturi (`percept_pname`) și valori posibile (`percept_pval`) | Semnificație |
|---|---|---|---|
| `ego_vehicle` | `ego` | `speed` (`5..130`), `requested_speed` (`90..140`) | Viteza actuală și viteza solicitată de șofer (km/h) |
| `gps` | `gps1` | `road_type` (`national_road`, `highway`, `urban`), `speed_limit` (`30..130`) | Tipul drumului și limita legală din hartă |
| `road` | `road1` | `surface` (`dry`, `wet`, `slippery`), `slope_type` (`flat`, `uphill`, `downhill`), `slope_percent` (`0..9`) | Starea suprafeței și înclinația drumului (%) |
| `road_elem` | `elem1`, `cw1`, `inter1`, `curve1`, `rc1`, `rw1` | `has_type` (`roundabout`, `highway_entry`, `highway_exit`, `acceleration_lane`, `roadworks`, `crosswalk`, `intersection`, `sharp_curve`, `railway_crossing`, `standing_water`), `rel_pos` (`front`, `current`, `back`, `front_right`), `rel_dist` (`m`), `controlled` (`true`/`false`), `barrier` (`open`/`closing`/`closed`), `signal` (`off`/`red`) | Elemente de infrastructură rutieră, poziție, distanță și stare |
| `traffic_sign` | `sign0..sign6` | `has_type` (`speed_limit`, `highway_ahead`, `roadworks_ahead`, `roundabout_ahead`, `slippery_road`, `steep_descent`, `stop`, `yield`, `school_zone_start`, `school_zone_end`, `residential_zone_start`, `residential_zone_end`), `value` (`50..130`), `rel_pos` (`front`, `back`), `rel_dist` (`m`) | Indicatoare rutiere și valorile asociate |
| `traffic_light` | `tl1` | `state` (`red`, `yellow`, `green`), `rel_pos` (`front`), `rel_dist` (`m`) | Semafor și culoarea activă |
| `vehicle` | `veh1..veh6` | `has_type` (`car`, `truck`, `van`, `bus`, `cyclist`, `ambulance`, `police`), `rel_pos` (`front`, `front_left`, `front_right`, `left`, `right`, `rear_left`, `roundabout_left`), `rel_dist` (`m`), `speed` (`km/h`), `brake_lights` (`on`/`off`), `lane_change` (`into_ego_lane`/`none`), `emergency_signals` (`on`/`off`) | Participanți la trafic și starea/manevra acestora |
| `pedestrian` | `ped1`, `ped2` | `state` (`waiting`, `crossing`, `walking_away`), `rel_pos` (`front`, `front_left`, `front_right`), `rel_dist` (`m`) | Pietoni în zona trecerilor de pietoni |
| `weather` | `weather1` | `has_type` (`clear`, `cloudy`, `overcast`, `rain`, `fog`), `intensity` (`light`, `moderate`, `heavy`), `visibility` (`40..500` m) | Condiții meteorologice și vizibilitate |

### 3.3 Prevederi legale implementate (Codul Rutier – OUG 195/2002 & HG 1391/2006)

- **Art. 49 OUG 195/2002** – limitele maxime de viteză pe categorii de drum (`50 / 90 / 130 km/h`) și respectarea indicatoarelor de limitare (`national_road_speed_limit_block`, `highway_speed_limit_block`, `descending_speed_limit_sign`, `reduced_speed_zone_exceeded`).
- **Art. 51 OUG 195/2002** – păstrarea unei distanțe suficiente față de vehiculul din față (`slower_lead_vehicle`, `unsafe_following_distance`, `lead_vehicle_braking`, `vehicle_cut_in`).
- **Art. 32 & 37 OUG 195/2002** – obligația reducerii vitezei și facilitării trecerii vehiculelor cu regim prioritar (`emergency_vehicle_approaching`).
- **Art. 60 OUG 195/2002 & Art. 136–138 HG 1391/2006** – reducerea vitezei și oprirea la trecerea la nivel cu calea ferată (`railway_crossing_*`).
- **Art. 52–59 & Art. 123 HG 1391/2006** – oprirea la semafor roșu/galben, indicator `STOP`/`yield`, reducerea vitezei la intersecții nedirijate, sensuri giratorii, treceri de pietoni, curbe periculoase, carosabil ud/alunecos, ceață densă și ploaie torențială (`traffic_light_stop`, `pedestrian_at_crosswalk`, `stop_or_yield_sign_approach`, `uncontrolled_intersection_approach`, `roundabout_*`, `sharp_curve_ahead`, `dense_fog_low_visibility`, `heavy_rain`, `slippery_road`, `standing_water_ahead`).

---

## 4. Exemple de cadre (câte unul din fiecare scenariu)

- **Scenariul 1 (`scenes/scene01/frames/frame07.clp`)** – încadrare pe banda de accelerare cu mașină rapidă în `rear_left` la 35 m → `highway_merge_caution` → **`false`**:
```clips
(ag_percept (percept_pobj ev) (percept_pname isa) (percept_pval event))
(ag_percept (percept_pobj gps1) (percept_pname isa) (percept_pval gps))
(ag_percept (percept_pobj gps1) (percept_pname road_type) (percept_pval highway))
(ag_percept (percept_pobj gps1) (percept_pname speed_limit) (percept_pval 130))
(ag_percept (percept_pobj ego) (percept_pname isa) (percept_pval ego_vehicle))
(ag_percept (percept_pobj ego) (percept_pname speed) (percept_pval 90))
(ag_percept (percept_pobj elem2) (percept_pname isa) (percept_pval road_elem))
(ag_percept (percept_pobj elem2) (percept_pname has_type) (percept_pval acceleration_lane))
(ag_percept (percept_pobj elem2) (percept_pname rel_pos) (percept_pval current))
(ag_percept (percept_pobj veh3) (percept_pname isa) (percept_pval vehicle))
(ag_percept (percept_pobj veh3) (percept_pname rel_pos) (percept_pval rear_left))
(ag_percept (percept_pobj veh3) (percept_pname rel_dist) (percept_pval 35))
```

- **Scenariul 2 (`scenes/scene02/frames/frame07.clp`)** – sens giratoriu la 10 m și vehicul în sens (`roundabout_left`, 30 m) → `roundabout_yield_vehicle` → **`false`**:
```clips
(ag_percept (percept_pobj ego) (percept_pname isa) (percept_pval ego_vehicle))
(ag_percept (percept_pobj ego) (percept_pname speed) (percept_pval 15))
(ag_percept (percept_pobj elem1) (percept_pname isa) (percept_pval road_elem))
(ag_percept (percept_pobj elem1) (percept_pname has_type) (percept_pval roundabout))
(ag_percept (percept_pobj elem1) (percept_pname rel_pos) (percept_pval front))
(ag_percept (percept_pobj elem1) (percept_pname rel_dist) (percept_pval 10))
(ag_percept (percept_pobj veh2) (percept_pname isa) (percept_pval vehicle))
(ag_percept (percept_pobj veh2) (percept_pname rel_pos) (percept_pval roundabout_left))
(ag_percept (percept_pobj veh2) (percept_pname rel_dist) (percept_pval 30))
```

- **Scenariul 3 (`scenes/scene03/frames/frame13.clp`)** – ploaie ușoară, drum ud și baltă (`standing_water`) la 55 m → `standing_water_ahead` → **`false`**:
```clips
(ag_percept (percept_pobj ego) (percept_pname isa) (percept_pval ego_vehicle))
(ag_percept (percept_pobj ego) (percept_pname speed) (percept_pval 80))
(ag_percept (percept_pobj weather1) (percept_pname isa) (percept_pval weather))
(ag_percept (percept_pobj weather1) (percept_pname has_type) (percept_pval rain))
(ag_percept (percept_pobj road1) (percept_pname isa) (percept_pval road))
(ag_percept (percept_pobj road1) (percept_pname surface) (percept_pval wet))
(ag_percept (percept_pobj elem1) (percept_pname isa) (percept_pval road_elem))
(ag_percept (percept_pobj elem1) (percept_pname has_type) (percept_pval standing_water))
(ag_percept (percept_pobj elem1) (percept_pname rel_pos) (percept_pval front))
(ag_percept (percept_pobj elem1) (percept_pname rel_dist) (percept_pval 55))
```

- **Scenariul 4 (`scenes/scene04/frames/frame12.clp`)** – dubă de pe banda stângă care taie fața la 35 m → `vehicle_cut_in` → **`false`**:
```clips
(ag_percept (percept_pobj ego) (percept_pname isa) (percept_pval ego_vehicle))
(ag_percept (percept_pobj ego) (percept_pname speed) (percept_pval 100))
(ag_percept (percept_pobj veh4) (percept_pname isa) (percept_pval vehicle))
(ag_percept (percept_pobj veh4) (percept_pname has_type) (percept_pval van))
(ag_percept (percept_pobj veh4) (percept_pname rel_pos) (percept_pval front_left))
(ag_percept (percept_pobj veh4) (percept_pname rel_dist) (percept_pval 35))
(ag_percept (percept_pobj veh4) (percept_pname lane_change) (percept_pval into_ego_lane))
```

- **Scenariul 5 (`scenes/scene05/frames/frame19.clp`)** – indicator `school_zone_start` la 20 m; activează fluentul `reduced-speed-zone = 30`, iar `ego` la 45 km/h declanșează `reduced_speed_zone_exceeded` → **`false`**:
```clips
(ag_percept (percept_pobj ego) (percept_pname isa) (percept_pval ego_vehicle))
(ag_percept (percept_pobj ego) (percept_pname speed) (percept_pval 45))
(ag_percept (percept_pobj sign3) (percept_pname isa) (percept_pval traffic_sign))
(ag_percept (percept_pobj sign3) (percept_pname has_type) (percept_pval school_zone_start))
(ag_percept (percept_pobj sign3) (percept_pname rel_pos) (percept_pval front))
(ag_percept (percept_pobj sign3) (percept_pname rel_dist) (percept_pval 20))
```

- **Scenariul 6 (`scenes/scene06/frames/frame14.clp`)** – trecere la nivel cu calea ferată la 15 m cu bariera închisă și semnal roșu → `railway_crossing_barrier` → **`false`**:
```clips
(ag_percept (percept_pobj ego) (percept_pname isa) (percept_pval ego_vehicle))
(ag_percept (percept_pobj ego) (percept_pname speed) (percept_pval 5))
(ag_percept (percept_pobj rc1) (percept_pname isa) (percept_pval road_elem))
(ag_percept (percept_pobj rc1) (percept_pname has_type) (percept_pval railway_crossing))
(ag_percept (percept_pobj rc1) (percept_pname rel_pos) (percept_pval front))
(ag_percept (percept_pobj rc1) (percept_pname rel_dist) (percept_pval 15))
(ag_percept (percept_pobj rc1) (percept_pname barrier) (percept_pval closed))
(ag_percept (percept_pobj rc1) (percept_pname signal) (percept_pval red))
```

*(Notă: în fișierele reale fiecare obiect conține și relația `partof = ev`, omisă parțial mai sus pentru concizie.)*

---

## 5. Manevra implementată (`maneuverValidityASK.clp`)

Decizia validată de sistemul expert se numește **`maintain-cruise-speed`**, interogată în fiecare ciclu prin fișierul `maneuverValidityASK.clp`:

```clips
(deffacts AGENT::maneuvers-to-validate
    (ASK maintain-cruise-speed)
)
```

---

## 6. Arhitectură și explicarea codului

### 6.1 Principiul de funcționare (*default `true`*, apoi analiza fiecărui cadru)
Sistemul rulează ciclic în trei module (`MAIN` → `PERCEPT-MANAGER` → `AGENT`):
1. **`PERCEPT-MANAGER`** șterge percepțiile ciclului anterior, incrementează `time` și încarcă percepțiile cadrului curent (`frame01.clp`, `frame02.clp`, ...).
2. **`AGENT`** copiază percepțiile în belief-uri temporare `ag_bel (bel_type moment)` (`salience 93`) și execută regula implicită **`initCycle-cruise-speed`** (`salience 89`), care **inițializează decizia pe `true` by default**:
   `(ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))`.
3. **Analiza cadrului curent**: regulile de fluent (`salience 50`) actualizează zonele persistente, iar apoi celelalte reguli din `DRIVER-AGENT.clp` (`salience 0`) evaluează percepțiile cadrului curent strict în LHS. Dacă o condiție de siguranță/legală sau o schimbare permisă de viteză se activează, regula **retractă `true` și inserează `false`**. Dacă nicio regulă de invalidare nu se activează, decizia rămâne **`true`**.
4. **`tell`** (`salience -50`) tipărește decizia finală, `hk-eliminate-moment-current-bel` (`salience -85`) șterge belief-urile de tip `moment` (păstrând `fluent`-urile), iar `time_end` (`salience -92`) măsoară timpul ciclului.


### 6.2 Sinteză a regulilor din `DRIVER-AGENT.clp`

| Scenariu | Nr. reguli | Reguli implementate |
|---|---|---|
| Implicit | 1 | `initCycle-cruise-speed` (inițializare `true` la începutul fiecărui cadru) |
| Scene 01 | 6 | `national_road_speed_limit_block`, `highway_speed_limit_block` (păstrează `true`), `highway_speed_limit_increase_allowed`, `highway_merge_caution` (`<= 50 m`), `highway_roadworks_approach` (`<= 120 m`, `> 100 km/h`), `highway_exit_approach` (`<= 100 m`, `> 90 km/h`) |
| Scene 02 | 5 | `roundabout_approach` (`<= 100 m`, `> 30 km/h`), `roundabout_entry_queue`, `roundabout_yield_vehicle` (`roundabout_left <= 40 m`), `inside_roundabout`, `roundabout_exit_crosswalk_caution` (`> 40 km/h`) |
| Scene 03 | 7 | `heavy_rain`, `rain_low_visibility` (`<= 120 m`), `moderate_rain_high_speed` (`> 80 km/h`), `slippery_road`, `standing_water_ahead` (`<= 70 m`), `wet_inclined_road` (`>= 4%`), `steep_inclined_road` (`>= 6%`) |
| Scene 04 | 5 | `slower_lead_vehicle` (`<= 80 m`, `v_spd < ego_spd`), `unsafe_following_distance` (`dist < ego_spd * 0.5`), `lead_vehicle_braking` (`<= 100 m`), `vehicle_cut_in` (`<= 50 m`), `emergency_vehicle_approaching` (`<= 150 m`) |
| Scene 05 | 7 | `enter_reduced_speed_zone` / `exit_reduced_speed_zone` (`fluent` 30 km/h), `reduced_speed_zone_exceeded`, `traffic_light_stop` (`<= 80 m`), `pedestrian_at_crosswalk`, `stop_or_yield_sign_approach` (`<= 50 m`), `uncontrolled_intersection_approach` (`<= 60 m`, `> 30 km/h`) |
| Scene 06 | 6 | `dense_fog_low_visibility` (`<= 100 m`), `sharp_curve_ahead` (`<= 120 m`, `> 50 km/h`), `railway_crossing_barrier`, `railway_crossing_red_signal`, `railway_crossing_approach_speed` (`<= 80 m`, `> 40 km/h`), `descending_speed_limit_sign` (`<= 100 m`, `ego_spd > lim`) |

### 6.3 Explicarea output-ului programului
Exemplu real de ieșire în consolă (Scenariul 5, cadrele 19–22 – ilustrând fluentul):
```text
   PERCEPT-MANAGER: time = 19
         [RULE] Inside reduced-speed zone (30 km/h limit) at 45 km/h; reducing speed.
         AGENT maintain-cruise-speed false
            <M> AGENT Decision time: 0.0 sec.
   PERCEPT-MANAGER: time = 20
         [RULE] Inside reduced-speed zone (30 km/h limit) at 38 km/h; reducing speed.
         AGENT maintain-cruise-speed false
            <M> AGENT Decision time: 0.0 sec.
   PERCEPT-MANAGER: time = 21
         AGENT maintain-cruise-speed true
            <M> AGENT Decision time: 0.0 sec.
```
- `PERCEPT-MANAGER: time = N` – numărul cadrului curent încărcat.
- `[RULE] ...` – mesaj explicativ afișat de regula care a invalidat menținerea vitezei (sau a blocat o cerere ilegală).
- `AGENT maintain-cruise-speed true|false` – decizia finală pentru cadrul curent (`true` = menține viteza; `false` = dezactivează/modifică viteza).
- `<M> AGENT Decision time: ... sec.` – timpul de inferență măsurat cu `(time)` (în FuzzyCLIPS 6.4 pe Windows, inferența per cadru este sub-milisecundă, sub rezoluția funcției `(time)`).

---

## 7. Rezultatele testelor de performanță

Fiecare scenariu a fost rulat de **`k = 5` ori** în FuzzyCLIPS 6.4 (`fz_clips.exe`) cu `?*ag-measure-time* = TRUE`. Toate cele 6 scenarii au obținut **0 erori** și **0 neconcordanțe** față de deciziile așteptate. Întrucât funcția CLIPS `(time)` raportează `0.0 sec.` per cadru (inferență `< 1 ms`), tabelul include și timpul total real de execuție măsurat extern (încărcare + reset + inferență completă pe scenariu):

| Scenariu | Cadre | Reguli executate (`?*totalNrRules*`) | CLIPS `(time)` / cadru | Timp total mediu (`k=5`) | Deviație standard (`sd`) | Medie / cadru |
|---|---:|---:|---:|---:|---:|---:|
| `scene01` | 25 | 1462 | `0.0 sec.` | `17.58 ms` | `0.63 ms` | `0.025 ms` |
| `scene02` | 25 | 1501 | `0.0 sec.` | `20.35 ms` | `3.57 ms` | `0.028 ms` |
| `scene03` | 25 | 1369 | `0.0 sec.` | `18.26 ms` | `0.99 ms` | `0.021 ms` |
| `scene04` | 23 | 1207 | `0.0 sec.` | `17.20 ms` | `0.22 ms` | `0.022 ms` |
| `scene05` | 23 | 1123 | `0.0 sec.` | `16.88 ms` | `0.68 ms` | `0.021 ms` |
| `scene06` | 23 | 1314 | `0.0 sec.` | `17.06 ms` | `0.83 ms` | `0.023 ms` |

### Graficul timpului mediu de decizie al agentului (toate scenariile, 01–06, 5 samples)

![Timp mediu de decizie al agentului pe cadru – grid 3×2, toate scenariile](./charts/scene_combined_time.png)

Timpul mediu de procesare per cadru (`< 1 ms`) este cu două ordine de mărime sub latența senzorilor (`15–50 ms`), ceea ce face sistemul expert adecvat pentru rulare în timp real.

---

## 8. Limite ale sistemului și posibilități de îmbunătățire

- **Limite:** decizie strict binară (`true`/`false`), praguri fixe (fără adaptare continuă la combinații de viteză + aderență), folosirea `fluent`-urilor doar pentru zona cu limită redusă din Scenariul 5, necesitatea setării manuale a `?*totalNrRules*` în `headers.clp`.
- **Îmbunătățiri:** utilizarea logicii fuzzy (prin **FuzzyCLIPS**) pentru tranziții graduale la distanță, vizibilitate și pantă; decizii multi-nivel (`maintain`, `decelerate_gentle`, `brake_hard`, `accelerate`); extinderea `fluent`-urilor la zone de lucrări și restricții de viteză; conectarea la un simulator (ex. CARLA) sau la un VLM precum *Dolphins* [1].

---
## 9. Contributii individuale
#### Mihai-Nicusor Stoica 
**Scenariile** 01-03
**Adaptarea initiala a framework-ului**
**Masurare performanta**

#### Adi-Bogdan Tuchila
**Scenariile** 04-06
**Redactarea documentatiei intiala**
**Cercetare senzori**

---

## 10. Referințe bibliografice

1. Y. Ma, Y. Cao, J. Sun, M. Pavone, C. Xiao, *Dolphins: Multimodal Language Model for Driving*, ECCV 2024, LNCS vol. 15103. https://doi.org/10.1007/978-3-031-72995-9_23
2. J. Stallkamp et al., *Man vs. Computer: Benchmarking Machine Learning Algorithms for Traffic Sign Recognition (GTSRB)*, Neural Networks, 2012.
3. E. Yurtsever, J. Lambert, A. Carballo, K. Takeda, *A Survey of Autonomous Driving: Common Practices and Emerging Technologies*, IEEE Access, 2020.
4. Ultralytics YOLOv8 Documentation (Object Detection & Real-Time Inference Benchmarks). https://docs.ultralytics.com/
5. M. Tran, W.-T. Tsai, *Acoustic-Based Emergency Vehicle Detection Using Convolutional Neural Networks*, IEEE Access, 2020.
6. Codul Rutier din România – OUG nr. 195/2002 și Regulamentul de aplicare (HG nr. 1391/2006). https://legislatie.just.ro/
