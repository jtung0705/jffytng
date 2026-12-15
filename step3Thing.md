
#### 1. Mapping the ERD to Tables

Here I am explaining how I turned my ER diagram into tables. I will explain each part of the diagram.

Normal Entities

The normal entities are Location, Type, Species, Boss, Run and Marriage. These were all made into their own tables with their own keys.

Weak Entities

There are two weak entities which are Encounter and Boss Battle. As an encounter needs a run to exist the key for Encounter is run_id and location_id. Likewise Boss Battle’s key is run_id and boss_no. This way there can be different Pokemon encountered on the same route in different runs (which is sort of the idea of a Nuzlocke).

1:N Relationships

To map the 1:N relationships I took the key of the “one” entity and put it into the “many” entity as a foreign key. For instance a boss can only be battled in one location so Boss has a location_id. A species has one main type so Species has a type_1_name. Most of the foreign keys came from this.

Evolution line was a little difficult to work out because species refers to itself. The evolution_line_id is just the id of the base form. So for example a split evolution or first evolution pokemon would point to it's base form. Think Shedinja/Ninjask and Nincada all being from Nincada even though Nincade evolves into Shedinja and Ninjask.

Marriage was the relationship that I had to think about the most. As a marriage is always two Pokemon I chose to just have two columns for the two pokemon instead of making a new table.

M:N Relationships

All of the M:N relationships were turned into their own tables. Available At was changed to Availability as a location can have multiple species and a species can be in multiple locations. Party was changed to Battle Party as a boss battle has multiple Pokemon and a Pokemon can battle multiple bosses.

I didn’t make columns for badges earned or death count as they could be obtained by a query 

#### 2. Relational Schema

**Bold** is the primary key and *italics* is a foreign key.

- LOCATION(**location_id**, location_name, location_type)
- TYPE(**type_name**)
- SPECIES(**species_id**, species_name, *type_1_name*, *type_2_name*, *evolution_line_id*, evolution_stage, is_legendary)
- AVAILABILITY(***location_id***, ***species_id***, **method**)
- BOSS(**boss_no**, boss_name, boss_role, badge_no, *location_id*, ace_level)
- RUN(**run_id**, start_time, end_time, outcome, *wipe_location_id*, *wipe_boss_no*)
- ENCOUNTER(***run_id***, ***location_id***, *species_id*, *current_species_id*, catch_result, nickname, gender, level_met, death_cause, *died_in_boss_no*, died_at)
- MARRIAGE(**marriage_id**, *run_id*, *partner_1_location_id*, *partner_2_location_id*, wedding_date, status)
- BOSS_BATTLE(***run_id***, ***boss_no***, fought_at, result)
- BATTLE_PARTY(***run_id***, ***boss_no***, ***location_id***, level_in_battle)

#### 3. Normalization

Well actually most of the normalization was done during design time but here is the result.

**1NF**: One value per cell. No array of types in a single field. Two fields for the two types. And for the two members of a marriage (Pokemon).

**2NF**: Relevant mainly for composite primary keys of two or three fields. The fields such as nickname and gender in Encounter require both the run and the location. The level in Battle Party requires the combination of run, boss and Pokemon. There are no additional fields in Availability.

**3NF**: No transitive dependencies. Initially I wanted to store the species name and types in the Encounter table which would lead to duplicate data entry. So now Encounter stores the species id and refers to Species table for details. Similarly Boss Battle only contains the boss id and the name and level are stored in Boss table. Also there is a separate table for Types to avoid repeated entry of “Water” and misspelling it somewhere.

#### 4. Integrity Constraints

The foreign keys for game related entities are set to cascade delete so that you cannot delete a route which has encounters associated with it.

There are some constraints which cannot be expressed as regular constraint because they refer to another table. E.g. checking that pokemon’s level is below boss’s level cap. These are marked as trigger as these will be implemented as triggers in MySQL.

**LOCATION**
- Primary key: location_id
- location_id should contain only uppercase letters, digits and underscore and should be between 3 and 20 characters long
- location_name should not be null and should be unique
- location_type should be one of Route, Town, City, Cave, Water, Building or Other (e.g. Egg)

**TYPE**
- Primary key: type_name

**SPECIES**
- Primary key species_id ranging from 1 to 386
- species_name must be unique, must not be empty and length of 1 to 10 characters
- Foreign key type_1_name referencing TYPE which must not be empty
- Foreign key type_2_name referencing TYPE may be empty but cannot be equal to type_1_name
- Foreign key evolution_line_id referencing SPECIES
- evolution_stage ranges from 1 to 3
- is_legendary defaults to false

**AVAILABILITY**
- Primary key combination of location_id, species_id and method
- Foreign key location_id referencing LOCATION
- Foreign key species_id referencing SPECIES
- method must be one of Grass, Cave, Surfing, Old Rod, Good Rod, Super Rod, Rock Smash, Gift, Trade or Static

**BOSS**
- Primary key boss_no ranging from 1 to 30
- boss_name must not be empty and length of 1 to 30 characters
- boss_role must be one of Rival, Gym Leader, Villain, Elite Four or Champion
- badge_no is unique and ranges from 1 to 8. Only for Gym Leaders. Not assigned otherwise.
- Foreign key location_id referencing LOCATION which must not be empty
- ace_level ranges from 1 to 100

**RUN**
- Primary key run_id auto increment never negative value
- start_time defaults to now and must precede end_time
- end_time optional when running
- outcome must be one of In Progress, Won, Wiped or Abandoned. Defaults to In Progress
- Foreign key wipe_location_id referencing LOCATION. Optional. Required when run was wiped. Otherwise empty.
- Foreign key wipe_boss_no referencing BOSS. Empty unless run was wiped at a boss