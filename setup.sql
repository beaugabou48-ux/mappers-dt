-- Dirt Town Map Makers forum: paste all of this into Supabase > SQL Editor > New query, then Run.
create table if not exists posts (
  id text primary key, board text not null check (board in ('bugs','ideas')),
  title text not null check (char_length(title) <= 120), body text not null check (char_length(body) <= 5000),
  author text not null default 'Someone' check (char_length(author) <= 40),
  status text not null default 'open' check (status in ('open','fixed')),
  created timestamptz not null default now());
create table if not exists replies (
  id text primary key, post text not null references posts(id) on delete cascade,
  body text not null check (char_length(body) <= 3000), author text not null default 'Someone' check (char_length(author) <= 40),
  created timestamptz not null default now());
create table if not exists guides (
  id text primary key, title text not null check (char_length(title) <= 120), body text not null check (char_length(body) <= 20000),
  section text, sort_order int, editor text, updated timestamptz not null default now());
alter table posts enable row level security;
alter table replies enable row level security;
alter table guides enable row level security;
drop policy if exists "public all" on posts;   create policy "public all" on posts   for all to anon using (true) with check (true);
drop policy if exists "public all" on replies; create policy "public all" on replies for all to anon using (true) with check (true);
drop policy if exists "public all" on guides;  create policy "public all" on guides  for all to anon using (true) with check (true);

-- Starting guides
insert into guides (id,title,body,section,sort_order) values
($g$basics$g$,$g$Editor basics: tabs, rows, saving$g$,$g$The Site Editor is split into tabs along the bottom: **GROUND**, **SCULPT**, **SHAPES**, **PAINT**, **WATER**, **ROADS**, **NATURE**, **MACHINES** and **MISSION**.

## How the editor remembers your work
- Every action you do becomes a **row** in the map's recipe (its history). When the map loads, the game replays all the rows in order.
- Click an existing row in the history to open it as **ROW n · TOOLNAME**. From there: [done] closes it, [use for next] copies its settings into the tool, [open tool] jumps to that tool.
- One click = one row. Three clicks with noise make three rows.
- A held brush stroke records one point per frame while the button is down, so long strokes make big rows.
- Settings you leave at their default are not written in the row.

## Saving
- Nothing is kept until you press **SAVE** (bottom right). If the panel shows **ROW 234 · WEATHER**, your change is done but not saved yet.
- Some tools need an extra confirm button before they write anything (for example **lay profile** in PROFILE).
- Your map lives in `Dirt Town\<id>\sites\<name>\<name>.toml`. The folder name must match the file name or the map won't show in the menu.

## Settings most tools share
- **BRUSH**: shape (`disc` by default), radius 6, hardness 0.5, jitter 0.
- **layer**: `over everything` or `on the ground`.
- **WHERE** limits where a tool acts: slope (0 to 90°), between heights, curve (`any`, `ridge`, `hollow`), stencil.
- WHERE settings are shared between tools, so a curve you set in NOISE is still on when you switch to WEATHER. Reset them when you change tools.

## Materials
sand, gravel, clay, asphalt, ice, snow, rock, road mix, concrete, duff, topsoil, moraine, dirt, quartz, quartz gravel, rusty ore.$g$,$g$Getting started$g$,1),
($g$camera$g$,$g$MISSION tab: editing the intro camera (briefing ride)$g$,$g$1. Open your map in the editor and go to the **MISSION** tab at the bottom.
2. In the mission list, pick **mission 0**.
3. Scroll to the **briefing ride** section and click [play] to turn on the preview.
4. To fix a shot: click its point on the timeline, [pause], move the camera where you want it, then click [key here] to replace the view at that moment.
5. [add key] adds a shot 2 seconds after the last one. [say here] adds or edits the caption at that moment. [ease] and [flow] on a shot smooth the movement.
6. The caption of a selected shot is edited in the **line** field.
7. [play] to review, [stop] to go back, then **save** the map.

If you generate maps with a script, regenerating after you hand-edit the camera will wipe your shots. Make later changes directly in the map file.$g$,$g$Editor tabs$g$,18),
($g$ground$g$,$g$GROUND tab: field, patch, noise, weather, erode, peak, profile, section$g$,$g$## field
The big control grid for the whole map's shape. Drag its handles to lift or drop large areas. Each handle you move adds a `field_move` row. The grid has a spacing (10 m) and a base height (30 m). There is no image import here; for that see SHAPES → heightmap.

## patch
Lays a small grid of handles (default 8 × 8 cells, one every 2 m) on the terrain. Each handle stores an **exact height in metres**. Select a handle and type its **height m** or drag it.
- **fill**: what material fills under it (`own top` by default).
- **cut**: lets the patch dig down, not only build up.
- **cells x / cells z**: grid size.

## noise
Adds natural bumps to the ground.
- **amplitude m** (2): how tall the bumps are.
- **noise scale m** (40): how wide they are. Small values make sharp ripples, which can look like stairs on slopes.
- **octaves** (3): layers of detail. **seed**: a different random pattern.
- **kind** (`value`) and **offset** (0).
- **whole site**: one click changes every cell, not just the brush disc.

## weather
Lets each material slump to its natural angle. **Rock stands**; loose stuff (dirt, sand, gravel) slides. The brush rim acts as a wall.
- **passes** (50): how many times it runs.
- **whole site**, **Run in editor**.

## erode
Water erosion with droplets: cuts gullies and leaves sediment at the bottom. Hard rock and the brush edge block it.
- **droplets** (20,000), **seed**, **whole site**, **Run in editor**.

## peak / valley
Raises a mountain or lowers a valley **in the bedrock**; the soil layers on top follow the shape.
- **material**, **radius**, **height** (drag to set; negative height digs a valley).
- **vary**, **noise scale** (60), **octaves** (3), **seed** add roughness to the shape.

## profile
Cuts a cliff or bank along a line.
1. Pick a **kind** (`cliff`…).
2. Click points on the terrain (the panel counts them, e.g. 2 points).
3. Click [lay profile]. Nothing is written until you do. [stop] and [clear] cancel.
4. **SAVE** right away.
Settings: floor on the left/right, foot offset, floor width, side margin (4 m), face angle (80°), relief (1.5 m) and relief scale (4 m), floor relief and floor scale, round (10 m), bedrock, rock wall, keep vegetation, seed.

## section
View only: shows a cut-through of the map so you can see the layers. It changes nothing.$g$,$g$Editor tabs$g$,10),
($g$machines$g$,$g$MACHINES tab: spawning vehicles and attachments$g$,$g$Use **MACHINES → SPAWN** to put vehicles on the map.

## Machines
dozer, excavator, large loader, compactor, truck, hauler, hooklift, dirt bike, track feeder.

## Attachments and equipment
tipper container, planing bucket, large bucket, rock bucket, bucket, tiltrotator, breaker, rock claw, forward station, wheeled crusher, screener, creek pipe.

## Tips
- Stranded machines (in a river, under a landslide) make a good objective.
- Place them by hand after the terrain is final, so later terrain changes don't bury them.$g$,$g$Editor tabs$g$,17),
($g$materials$g$,$g$Tips: ground materials and digging$g$,$g$- Rock does not slide ("rock stands"). Loose ground such as dirt does.
- Bare rock only on true cliffs (above about 50°). Below that, a few metres of dirt and clay over rock keep the ground diggable.
- Keep sand under the water, a muddy strip at the edge, and grass or brush right down to the river for believable banks.
- A slide of moraine and dirt from a ledge down to the water tells the story of a vehicle that fell.$g$,$g$Tips & tricks$g$,31),
($g$nature$g$,$g$NATURE tab: trees, rocks, forest floor, swamp$g$,$g$## tree
Places one tree. **species** (`site's own`), scale (0.7 to 1.3), lean (0 to 5°).

## tree brush
Paints trees: pine, birch, oak. radius, hardness, **strength** (0.5), scale, lean.

## thin trees
Removes trees with a brush. **strength** (1), pick which species.

## rock
Places one rock.
- **extents** (1.2 × 1.2 × 1.2 m), size (0.6 to 2.4), weight, **moss** (0 to 1).
- **sink**: how deep it sits. random turn, margin, pile, replace.

## rock brush
Scatters rocks, 6 per click. moss (0.3), sink (0.35 to 0.82), size, strength (0.06).

## clear rocks
Removes rocks with a brush, over the whole site, or inside a stencil.

## forest floor
Builds a whole forest floor in one go. Rocks rest on the final terrain.
- **STAND**: tree spacing (7.3 m), vary, scale, octaves, seed.
- **HUMMOCKS**, **SCRUB**, **HEATH**.
- **ISLAND**: rise height, material (`duff`), topsoil depth (0.6 m), road fade (6 m).
- **ROCKS**: 240 rocks per hectare, size, sink, moss.
- **whole site**.

## swamp
A wet area. Water is laid to the level, then flows.
- **BASIN**: pool (0.3), basin (0.6), shore (1).
- **BED**: material (`topsoil`), density, bed depth (0.5 m).
- **TUSSOCKS**, **PLANTS**: sedge (`ditch`), rim (`scrub`).

## Load time
Every tree and rock adds load time. Group trees into clusters, and test big forests before adding more.$g$,$g$Editor tabs$g$,16),
($g$paint$g$,$g$PAINT tab: paint, vegetation, thin vegetation, paint mask, stencil$g$,$g$## paint
Paints a surface layer of material, e.g. a 0.15 m skin of sand.
- **material**, **depth m** (0.15), **taper**.
- **to bedrock**: paints all the way down.
- **set density**, **set wetting front**, layer and WHERE.
- Check the result with COLUMN: hovering shows e.g. sand 0.15 m.

## vegetation
Paints plants only; no soil moves. Kinds: grass, hay, heath, ditch, scrub, lawn, flowers. **strength** (1).

## thin vegetation
Removes the chosen plant kinds where you brush.

## paint mask
Pick a cover or vegetation cover row (from the map or the history), then paint where it should appear.

## stencil
Creates named zones that other tools can use (WHERE → stencil, missions).
1. Type a name in **new stencil**.
2. Paint or erase the area. **stencil overlay** (0.45) controls how visible it is.
Nothing is saved until the stencil has a name.$g$,$g$Editor tabs$g$,13),
($g$publish$g$,$g$Tips: publishing and sharing$g$,$g$- Keep your published Workshop version as your safe copy, and work on a V2 alongside it.
- Zip the map folder (from your Dirt Town **sites** folder) to share it.
- A short trailer (about 30 s, cuts on the music's beat, skip the loading screen) and a few clean screenshots sell the map. Music flagged by YouTube Content ID may get a claim; it is fine on Discord and Steam.$g$,$g$Tips & tricks$g$,33),
($g$roads$g$,$g$ROADS tab: roads, curves, extending, wear$g$,$g$## road
Click points to lay a road.
- **Presets**: PLAIN, ALLEY, RESIDENTIAL, STREET, AVENUE, BOULEVARD, COUNTRY, DIVIDED, LANE, MAIN, SINGLE TRACK.
- **Layers**: paved, dirt, rail or aisle.
- **width** (6 m), **margin** (6 m; 0 for rail and aisle), **smooth** (20) to soften the line.
- **grade**: shapes the ground under the road. **firm**, **one way**, **builder**, **ditch**.
- **material** for dirt roads: road mix by default, or any material.

## Curving and extending
- Drag a node's handle to bend the road there (tangent).
- Pull from the last node to add another segment.

## road wear
Brush on wear and damage. **strength** (0.5).
- paved ruts (0.03 m), dirt ruts (0.12 m), surface wear (0.025 m).
- **potholes** (2 to 100 per 100 m), edge break (0.6 m).

Parking lots and race tracks are also in this tab; they aren't covered here yet.$g$,$g$Editor tabs$g$,15),
($g$sculpt$g$,$g$SCULPT tab: raise, lift, lower, flatten, smooth, terrace, clone, spread$g$,$g$All SCULPT tools are brushes: hold the mouse button to keep applying. Most have **keep vegetation**, **set density** and **follow slope**, plus the shared BRUSH and WHERE settings (see Editor basics).

## raise
Adds material on top.
- **fill**: which material (`own top` = whatever is already there, or pick clay, sand…).
- **thickness m/s** (1): metres added per second while held.

## lift
Raises the ground **with its layers, grass and water, without adding material**. Only radius, hardness and thickness m/s. Good for moving a finished area up.

## lower
Digs down. **thickness m/s** (1).

## flatten
Levels the ground to a height.
- **height m** (2), or [pick height] to copy the height of a spot you click.
- **fill** for the material it adds where it builds up.

## smooth
Softens bumps. **power /s** (2). Run it a few passes on slopes to remove ripples.

## terrace
Makes steps.
- **height m** (2) or [pick height], **step m** (1) for the step size.

## clone
Copies ground from one place to another. **power /s** (2).

## spread
Spreads a thin layer of material. **fill**, **thickness m** (0.3).

## Brush shapes
Open the palette with the `disc` button. Besides disc there's a **PROCEDURAL** section: soft, ring, hard disc, bowl, dome, cone, crack branching, crack mudplates, splatter blobs, scatter dots, boulder field…
These shapes are grayscale images: **white = full strength, black = nothing**. On image brushes, hardness is ignored.$g$,$g$Editor tabs$g$,11),
($g$shapes$g$,$g$SHAPES tab: pile, block, ramp, pad, cover, spikes, trees, heightmap…$g$,$g$SHAPES places one finished object per click. You can edit its numbers after placing it.

## pile
A heap of material. x, z, radius (6), height (3), **material**, **firm**, density (`the material's`), layer (`on the ground`).

## block
A rectangular block of material. Size x, size z, height, turn (yaw).

## ramp
Rises along its local Z to the height at the far edge. A negative Z size flips the ramp the other way.

## pad
A flat platform at an exact height, with a sloped **margin** (8 m) around it. Great for building sites and parking areas.

## cover
A thin covering layer (0.15 m) over a rectangle. Can use an image as a mask.

## vegetation cover
Grass over an area. vary, scale, octaves, seed; **whole site**, **worn**, **under the stands**.

## spikes
Scattered small spikes of material: height (0.3 m), fraction (0.05), spacing, density.

## trees
A group of trees. radius (15), count (20), seed, max slope (30°), **species**, mask.

## thin
Draw an outline; thins the trees inside it. **keep** (0.3 = keeps 30%), feather (5 m).

## pond
Fills the finished terrain up to a water level inside a disc. radius (8), **level**.

## heightmap (image import)
Imports a grayscale image as relief.
- **x, z**: centre. **size x / size z**: metres covered.
- **low / high**: black = base height + low, white = base height + high.
- **file**: the image, placed in your map folder. 8-bit and 16-bit grayscale both load.
- Heightmaps add on top of each other, so you can stack a coarse one and a fine detail one.
- Use 16-bit images for tall relief: 8-bit only has 256 steps and leaves visible terraces.$g$,$g$Editor tabs$g$,12),
($g$terrain$g$,$g$Tips: smooth terrain and heightmaps$g$,$g$- Heightmaps add up: the game stacks heightmap layers. A coarse heightmap plus a fine correction layer gives smooth slopes on tall maps.
- Regular ripples or "stairs" on slopes usually come from fine, high-frequency noise (around 4 m) on the slopes. Use broad, gentle relief and smooth the terrain a few passes.
- Tall relief over few height levels can also step: around 300 m of height over 256 levels makes steps of about 1.2 m.
- A landslide or debris pile reads best as a real mound of loose material (moraine, gravel, sand) that players can actually dig through.$g$,$g$Tips & tricks$g$,30),
($g$test$g$,$g$Testing your map: always start a New game$g$,$g$- After changing the terrain or regenerating a map, launch a **New game**, not **Continue**. A save keeps the old terrain, so you will not see your changes.
- Test on a small map first. Two 256 m test maps with the same slope (one rock, one dirt) tell you in a minute what a full map takes ages to show.
- Take a screenshot of any problem spot (slopes, banks) so you can compare before and after.$g$,$g$Getting started$g$,2),
($g$trees$g$,$g$Tips: trees, rocks and load times$g$,$g$- Dense forest on slopes, an uneven tree line, and mossy half-buried rocks make a map feel alive.
- Every tree and rock costs load time. Grouping trees into clusters cut one map's load from 98 s to 26 s. Around 28,000 trees is heavy, so test it.
- Single placed boulders cannot be sunk into the ground, so use fewer and smaller ones; buried rocks come from the forest-floor ground setting.
- Stones in the riverbed upstream make rapids.$g$,$g$Tips & tricks$g$,32),
($g$water$g$,$g$WATER tab: water to level, pour water, spring$g$,$g$## water to level
Fills water up to an exact surface height inside the brush disc.
- **height**: the water surface in metres. Use [pick height] to copy it from the terrain.
- radius (6), layer.

## pour water
Pours water with a brush while you hold the button. **thickness m/s** (3).

## spring
Adds water **continuously**, like a spring on a hillside. This is what feeds a flowing river.
- **rate** in m³/s (0.1 by default). Raise it for a stronger river.
- radius, or a rectangle (rect x, rect z) with a closed edge.
- The water only flows when the simulation runs (Run).

## Tips
- Ponds and water to level make still water. For a river that moves, put springs upstream.
- Keep sand under the water and mud at the edge for natural banks.$g$,$g$Editor tabs$g$,14)
on conflict (id) do nothing;
