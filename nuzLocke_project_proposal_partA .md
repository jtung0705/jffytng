# Wedding Nuzlocke
**Pokemon runs** with additional rules.

Name: Jeffery Tung

### Step I. Database Requirements and Planning

#### 1. Purpose and Goals

Nuzlocke is a fan made challenge for Pokemon games. It's a very challenging way to play the games. There are certain rules you need to follow:
- You **MUST** catch the first Pokemon encountered in a location.
- You **MUST** release a Pokemon if it fainted.
- Every Pokemon **MUST** be given a name.

If your entire team faints during a battle you will fail the run regardless of whether you have other Pokemon left in the PC.

This database is used to store information about each run and how it ended. The game chosen is Pokemon Emerald because many people do this with it. Information gathered may assist players in playing better and avoiding silly mistakes such as knowing what bosses tend to give wipes and/or which mons tend to survive until the end. Also this is the "Wedding" version of nuzlocke where the mons are married in couples hence all the marriage related things.

#### 1.1 Glossary

| Term | Meaning |
|---|---|
| Run | An attempt at the game. |
| Location | Where a Pokemon can be obtained such as routes, caves, trades etc. |
| Encounter | First Pokemon met at a location. |
| Dead | A Pokemon which reached 0 HP and cannot be used anymore. |
| Boss | Battles that must be won to progress. Such as your rival, champion, members of the evil team etc. |
| Boss Ace Level | The level of the strongest pokemon of the next boss. |
| Champion | The final boss before the credits roll. Winning against the champ results in winning the game. |
| Wipe | Losing a run. Occurs when your entire team fainted. |
| Abandoned | When you simply gave up on a run without winning or wiping. |

### 2. Business Rules

#### 2.1 Identity rules

| ID | Business Rule |
|---|---|
| 01 | Every captured pokemon will have a single nickname assigned. No two captured pokemon can have the same name within the same run. |
| 02 | There will also be a pokedex number for each species ranging from #1 to #386. |
| 03 | Each location will have an ID and Name associated with it. No two locations will have the same name. |
| 04 | Each boss will have a unique boss number. |
| 05 | Each run will have a unique run ID. |
| 06 | Each encounter will be identified by its location and run ID. |
| 07 | Each marriage will have a unique ID which will increment by one for each marriage. No two marriages will share a marriage ID even across different runs. |
| 08 | Each type will be identified by its name. No two types will have the same name. |
| 09 | Each boss fight will be identified by its run ID and boss number. |

#### 2.2 Relationship rules

| ID | Relationship | Business Rule |
|----|--------------|---------------|
| 10 | PRIMARY_TYPE | There is one main type for each species. A type may be the main type of zero or more species. |
| 11 | SECONDARY_TYPE | At most one additional type per species which cannot be the main type. A type may be the second type of zero or more species. |
| 12 | AVAILABLE_AT | There are zero or more species available at a location. A species may appear at zero or more locations. |
| 13 | RECORDS | Zero or more encounters per run. An encounter belongs to only one run. |
| 14 | AT | Zero or more encounters per location. An encounter occurs at only one location. |
| 15 | CAUGHT_AS | There are zero or more encounters of a species. An encounter involves only one species. |
| 16 | CURRENTLY | A species may be the current species of zero or more caught pokemon. A caught pokemon has only one current species. |
| 17 | MARRIED_IN | Exactly two pokemon per marriage. A pokemon may belong to at most one marriage. |
| 18 | FIGHTS | Zero or more boss fights per run. A boss fight belongs to only one run. |
| 19 | AGAINST | Zero or more bosses per boss fight. A boss fight involves only one boss. |
| 20 | IN_PARTY | One to three couples (i.e., 2, 4, or 6 pokemon) participate in a boss fight. A pokemon may participate in zero or more boss fights. |
| 21 | DIED_IN | Zero or more pokemon die in a boss fight. A pokemon may die in at most one boss fight. Otherwise their cause and time of death is recorded. |
| 22 | WIPED_AT | Zero or more runs were wiped at a location. A run was wiped at at most one location. |
| 23 | WIPED_BY | Zero or more runs wiped by a boss. A run was wiped by at most one boss who must be an opponent encountered during the run. |
| 24 | IN_LINE | Every species belongs to exactly one evolution line which takes its name from the first member of the line. This first member evolves into one or more members of its line including itself. |
| 25 | HELD_AT | Zero or more bosses held at a location. Each boss is held at exactly one location. Certain bosses such as rivals and leaders of evil teams may appear multiple times but these appearances are counted as separate bosses. |

#### 2.3 Constraint rules

| id | business rule |
|----|---------------|
| 26 | **first catch rule** : there is only One encounter for a location per run. |
| 27 | all caught pokemon must have a nickname which is between 1 and 10 characters long. Non-caught pokemon do not have nicknames. |
| 28 | every caught pokemon has a single gender which may be male, Female or Genderless. |
| 29 | a pokemon is born into the form in which it is caught. This may change through evolution but will always remain within the same line. |
| 30 | when a pokemon is fainted it is considered dead and cannot participate in battles anymore. For every fainted pokemon there is recorded One reason for its death (Boss Battle, Trainer, Wild Pokemon or Poison). Also the date and time is stored. |
| 31 | marriage consists of pairing two caught pokemon from the same run together. Both pokemon must be alive and either male/Female or both Genderless. |
| 32 | in case One member of a marriage dies the other becomes widowed and cannot participate in battles anymore. |
| 33 | marriages can be either Married or Widowed. Should One of the members die the marriage status switches to widowed. |
| 34 | only married pokemon can participate in boss battles. Both members must be present in the party. |
| 35 | gym leaders must be battled in badge order i.e. 1 to 8. |
| 36 | the Elite Four can only be battled once all 8 badges are obtained. They are battled in their fixed order followed by the champion. |
| 37 | per run each Boss Battle can happen at most once. |
| 38 | the final boss is the champ. After the credits the game is finished and nothing is saved afterwards. |
| 39 | in case a run has been Wiped it must save the location. If the wipe occurred during a Boss Battle this information about the boss is also saved. Otherwise no information is saved. |
| 40 | once a location, Species or boss has been used in a run it cannot be deleted. |

#### 2.4 derivation

| id | business rule |
|----|---------------|
| 41 | number of deaths for a run is the number of pokemon that died. |
| 42 | number of badges for a run is the number of gym battles won. |
| 43 | a couple is "happy ever after" if at the end of the game they are still married and both alive. |
| 44 | win rate is the ratio of won runs over won or Wiped runs. |

### 3 to 7. Entities, Relationships, attributes and Domains, and key constraints

#### 1. Location entity

| attribute | domain |
|-------------|----------------------------------------------------------------|
| location_id (pk) | text. Only contains capitals, numbers and underscores. Length 3 to 20. Must be unique. Think  'route_2', 'granite_cave' etc. |
| location_name | text. Must be unique |
| location_type | either 'route', 'town', 'city', 'cave', 'water', 'building', 'other', 'divewater' |

#### 2. Type entity

| attribute | domain |
|-----------|--------|
| type_name (pk) | text. This was separated into its own table so that i don't have to write out the types many times. |
<!-- something something too much water -->

#### 3. Species entity

| attribute | domain |
|---------------------|-------------------------------------------------------------------------------------------|
| species_id (pk) | integer. Between 1 and 386. The pokedex number. For the sake of the game, most of the encounters will be #252 and above. |
| species_name | text. Between 1 and 10 characters. Must be unique regardless of case |
| type_1_name (fk) | text. Reference to type_name in type table. Primary type for each Species |
| type_2_name (fk) | text. Reference to type_name in type table. Secondary type for each Species |
| evolution_line_id (fk) | integer. Reference to species_id in Species table. Uses the id of the first pokemon in an evolution line which isn't necessarily the smallest id. Ex: Azurill (#298) is the first pokemon in its evolution line although Marill is #183. |
| evolution_stage | integer. From 1 to 3 |
| is_legendary | boolean. Default value is false |

#### 4. Availability entity (this links Location and Species)
| attribute | Domain |
|---|---|
| location_id (pk, fk) | text. This refers to location_id in location table. |
| species_id (pk, fk) | Whole number. This refers to species_id in species table. |
| method (pk) | text. Possible values are 'Grass', 'cave', 'surfing', 'old rod', 'good rod', 'super rod', 'rock smash', 'mystery gift', 'Trade', 'static' |
<!-- do i need trade or static? nuzlockes are solo i feel like ts makes it so difficult -->

#### 5. Boss entity
| attribute | Domain |
|---|---|
| boss_no (pk) | Whole number from 1 to 30. The sequence in which they appear in the game. |
| boss_name | text. 1 to 30 long. |
| boss_role | text. Possible values are 'rival', 'gym leader', 'Villain', 'elite four', 'champion' |
| badge_no | Whole number from 1 to 8. Required for gym leaders. Unique for each. Empty for others. |
| location_id (fk) | text. This refers to location_id in location table. The location of the Boss battle. |
| ace_level | Whole number from 1 to 100. |

#### 6. Run entity
| attribute | Domain |
|---|---|
| run_id (pk) | Whole number. Automatically incremented. Cannot be below 0. Unique per Run. |
| start_time | Date and time. Defaults to current time. Must be prior to end_time. |
| end_time | Date and time. Can be empty if Run is ongoing. |
| outcome | one of these: 'in progress', 'won', 'Wiped', 'abandoned'. Defaults to 'in progress'. |
| wipe_location_id (fk) | text. This refers to location_id in location table. Required if Run was Wiped. Otherwise empty. |
| wipe_boss_no (fk) | Whole number. This refers to boss_no in Boss table. Only populated if Run was Wiped at a Boss. |

#### 7. Encounter entity (weak, the Run owns it)
| attribute | Domain |
|---|---|
| run_id (pk, fk) | Whole number. References the run_id field in Run table. Part of primary key. |
| location_id (pk, fk) | text. References the location_id field in location table. |
| species_id (fk) | Whole number. References the species_id field in species table. The species at Encounter. Must be a species available at this location. |
| current_species_id (fk) | Whole number. References the species_id field in species table. Current species. Must be on same line as species_id. Null if not caught. |
| catch_result | either 'caught', 'fled' or 'knocked out'. |
| nickname | text. Between 1 and 10 characters long. Required if caught otherwise null. Cannot have duplicate nicknames within same Run. |
| gender | either 'Male', 'Female' or 'genderless'. Required if caught otherwise null. |
| level_met | Whole number between 1 and 100. |
| death_cause | either 'Boss battle', 'Trainer', 'wild pokemon' or 'Poison'. Null means either alive or not caught. |
| died_in_boss_no (fk) | Whole number. Together with run_id references Boss battle table. Only populated if death_cause is 'Boss battle'. |
| died_at | Date and time. Only populated if it died. Must be within the Run. |

#### 8. Marriage entity
| attribute | Domain |
|---|---|
| marriage_id (pk) | Whole number. Not less than 0. Unique for each marriage. |
| run_id (fk) | Whole number. References the run_id field in Run table. Shared with both encounters. |
| partner_1_location_id (fk) | text. Together with run_id references Encounter table. first member of couple. |
| partner_2_location_id (fk) | text. Together with run_id references Encounter table. second member of couple. Cannot be same as first. |
| wedding_date | Date and time. Must be within the Run. |
| status | either 'married' or 'widowed'. Initially 'married'. |

#### 9. BOSS Battle entity (weak, the RUN owns it)
| attribute | Domain |
|---|---|
| run_id (pk, fk) | whole number. Foreign key to run_id on RUN table. Primary key together with boss_no. |
| boss_no (pk, fk) | whole number. Foreign key to boss_no on BOSS table. |
| fought_at | Date/time. Must be within the RUN. |
| result | either 'won' or 'lost'. |

#### 10. Battle Party Entity (connects BOSS Battle and Encounter)
| attribute | Domain |
|---|---|
| run_id (pk, fk) | whole number. Primary key together with boss_no. Foreign key to BOSS Battle table. |
| boss_no (pk, fk) | whole number. Primary key together with run_id. Foreign key to BOSS Battle table. |
| location_id (pk, fk) | text. Primary key together with run_id. Foreign key to Encounter table. The pokemon used. |
| level_in_battle | whole number between 1 and 100. Not higher than the BOSS's ace_level. |

#### Relationships

| relationship | entities | cardinality | participation |
|---|---|---|---|
| primary_type | TYPE and SPECIES | 1:n | partial and total |
| secondary_type | TYPE and SPECIES | 1:n | partial and partial |
| available_at | LOCATION and SPECIES (via AVAILABILITY) | m:n | partial and partial |
| IN_LINE (recursive) | SPECIES and SPECIES | 1:n | partial and total |
| HELD_AT | LOCATION and BOSS | 1:n | partial and total |
| records (identifying) | RUN and Encounter | 1:n | partial and total |
| at | LOCATION and Encounter | 1:n | partial and total |
| CAUGHT_AS | SPECIES and Encounter | 1:n | partial and total |
| currently | SPECIES and Encounter | 1:n | partial and partial |
| married_in | marriage and Encounter | 1:n | total and partial |
| HAS_MARRIAGE | RUN and marriage | 1:n | partial and total |
| fights (identifying) | RUN and boss_battle | 1:n | partial and total |
| against | BOSS and boss_battle | 1:n | partial and total |
| in_party | boss_battle and Encounter (via battle_party) | m:n | total and partial |
| died_in | boss_battle and Encounter | 1:n | partial and partial |
| wiped_at | LOCATION and RUN | 1:n | partial and partial |
| WIPED_BY | BOSS and RUN | 1:n | partial and partial |

NOTE: there are two Relationships from TYPE to SPECIES. The first One (primary_type) is for the primary TYPE of a SPECIES. The second One (secondary_type) is for the secondary TYPE of a SPECIES if it has One. There are also two Relationships from SPECIES to Encounter. The first One (CAUGHT_AS) is for the form of the pokemon at the time of Encounter. The second One (currently) is for the current form of the pokemon (after evolution).

### 8. Users and Access Scope

| user TYPE | Description | Access Scope |
|---|---|---|
| Runner | the guy who plays the game and logs his runs | he cannot access the database himself. He will see his runs, catches, marriages, BOSS fights and stats through the Tracker app. |
| Tracker app | the application to track your runs | can access everything in the game. Can insert and update runs, catches, marriages, BOSS fights and parties. Cannot delete anything. |
| Content editor | person responsible for adding and updating the game Data | can insert/update locations, types, SPECIES and bosses. Cannot delete items that have been used by a RUN. |
| Data analyst | person responsible for analyzing difficulty of game and longest living mons | can read each table |

<!-- think like serebii or some shit -->
### 9. Data population

All the Data related to the game such as locations, types, SPECIES, LOCATION of SPECIES and bosses will be populated using actual Data from Pokemon Emerald. Similarly, runs, catches, marriages, BOSS fights and parties will also be populated. There will be minimum of 15 rows for each table.

- locations, SPECIES, pokedex numbers, LOCATION of SPECIES and bosses will be taken from Bulbapedia which is a large fan made site containing almost all the pokemon Data. (https://Bulbapedia.bulbagarden.net/)
- other things about runs such as nicknames and time will be generated using Faker python tool. (https://pypi.org/project/Faker/)

### step ii. Entity-relationship diagrams

![Crow's Foot ER diagram](<CROW FEET - mermaid.png>)
<!-- need do the other one soon bruh -->