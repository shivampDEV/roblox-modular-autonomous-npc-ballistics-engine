# Project Title: Strike Zero

**Author:** Shivam Patel

Copyright (c) 2026 Shivam Patel. All Rights Reserved.

**Project Status:** Core engine, custom binary serialization, 3D ballistics, and multi-rig framework completed; content/map is still in progress.
## Project Metrics

**Total Lines of Code In Use (LOC)**: ~12,397

**Total Files In Use: 74**

**Optimization**: Reduced >1000ms networking spikes to a network ping of around ~25-40ms.

**Optimization**: Reduced memory leaks. Memory usage now averages ~1100-1300 MB (Megabytes) - Depending on device. *This number is based on mobile & computer stress testing

**Optimization**: Improved NPC simulation and networking bandwidth allowing for ~200+ autonomous agents to be active at once. (Numbers may vary a little based on network quality & server location)
>[!NOTE]
>**Important Notice**: Strike Zero was engineered iteratively inside Roblox Studio across **4,000+ saved versions** before exporting the '.luau' codebase to GitHub for review.
>**[View version history](Version_History/Version_History.md)** for more context.

>[!IMPORTANT]
>## Architecture Overview
>Strike Zero is a server-authoritative autonomous NPC behavior or rule-based combat NPC-engine game that utilizes 3D projectile physics engine, bitpacked network replication, and custom tree behaviors engineered in Luau for Roblox. Ultimately the server-hierarchy infrastructure is aimed to eliminate severe network latency (>1,000 ms lag spikes) caused by Roblox’s default instance replication during multi-agent stress test. I replaced the standard replication with custom byte-level buffer serialization (which uses binary code) to structure large packets of data into smaller packets of raw bytes to be networked to the client for visual reconstruction, reducing state network ping to around ~25-40 ms.
```mermaid
flowchart LR;
subgraph Legend["Legend"];
  direction LR;
  Game["Game"]~~~~Server["Server"]~~~~ReplicatedStorage["Replicated Storage"]~~~~Client["Client"]~~~~Network1["Network"];
end;
style Game fill:#C83030;
style Server fill:#C86464;
style ReplicatedStorage fill:#6464C8;
style Client fill:#326432;
style Network1 fill:#C86400;
```
```mermaid
flowchart TB



GameRequests[Game requests an Autonomous NPC] --> ProcessReq["(Section 1)\n Server engine renders a low-poly NPC model based on type & settings"] --> TreeBehavior;
ProcessReq --> DB["(Section 6) Update database with NPC configuration settings & share with clients"] <--> visual_movement;
ProcessReq ---> ServerTick["(Section 1) Server tick starts & requests packaged data"] --> Network["(Section 1) Send raw processed data to client"]--> client;
bytePackaging["(Section 2)\n A module packs requested positional data"] <---> ServerTick;
subgraph TreeBehavior ["(Section 1) Autonomous NPC Behavior Tree"];
  direction LR;
  behavior["Tree behavior initiated by server engine, simulating movement & combat"] --> 
  tracking["Behavior tracks player movement, line-of-sight, & obstacles"] --> 
  computes["(Section 3) Behavior computes movement & projectiles"] --> spatialQueries["(Section 4) Spatial queries module simulates projectile-like raycasting & space calculations"] --> simulation["Movement & ballistic physics is simulated on server"] --> physics_data["Calculated data is networked to the client"]
end;
TreeBehavior --> Network;
subgraph client ["Client Device"];
  direction TB;
  clientProcessing["Client receives data & processes"]
end;
client --> visuals;
client --> visual_movement;
subgraph visuals ["(Section 7) Client Visual Effects Rendering"];
  direction LR;
  clientVFX["Processes sent visual data to render server simulated calculation & initiates a visual effect behavior tree"] -->
  VFX_Behavior_Tree["Certain visual behaviors initiated & rendered like projectiles/abilities with unique effects"] --> PoolingSystem["(Section 8) An object pool finds, stores, & reuses visual effects when needed, ensuring there are no memory leaks or cache bloat"]
end;
subgraph visual_movement ["(Section 5) NPC Configuration & Reconstruction"];
  direction TB;
  bytePackaging2["(Section 2)\nA module unpacks given data and returns processed useable data"] <---> unpackData;
  bytePackaging2~~~~unpackData;
  check{"Does NPC exist on client?\n(Section 6: Check client database)"}
  check -->|"Yes (True)"| unpackData["Unpack serialized byte data"] --> updPos["Update movement & animations initiated by processed data"];
  check -->|"No (False)"| updatePositional["Render NPC model from data type provided"] --> initClientNPC["Store NPC in a client database to be updated next server tick"];
end;

subgraph player_weapon ["Client Weapon Configuration"];
  direction TB;
  computes1["(Section 3) Behavior computes movement & projectiles"] <--> spatialQueries1["(Section 4) Spatial queries module simulates projectile-like raycasting & space calculations"] <--> Server_W;
  vsClient["(Section 7) Client visual render engine detects tool/combat usage"] <--> Server_W["(Section 9) Processes & verifies projectile hit detection behavior"] --> networked["Projectile data networked to be visually replicated"];
end;
player_weapon --> visuals;


style GameRequests fill:#C83030;
style ProcessReq fill:#C86464;
style TreeBehavior fill:#C86464;
style spatialQueries1 fill:#6464C8;
style computes1 fill:#6464C8;
style DB fill:#6464C8;
style bytePackaging2 fill:#6464C8;
style bytePackaging fill:#6464C8;
style ServerTick fill:#C86464;
style Network fill:#C86400;
style client fill:#C86400;
style visuals fill:#326432;
style visual_movement fill:#326432;
style networked fill:#C86400;
style vsClient fill:#326432;
style Server_W fill:#C86464;
```

## Module Index & Data Flow Overview

* Section 1 – **Autonomous NPC Core & State Engine** - [ServerScriptService/Firesystem_AI_Origin.luau](ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau) (~3203 LOC - Server Script)


* Section 2 – **Binary Buffer Serialization** - [ReplicatedStorage/SerializationLibrary.luau](ReplicatedStorage/SerializationLibrary.luau) (~38 LOC - Module)


* Section 3 – **NPC Combat & Pathfinding Helper** - [ServerScriptService/Firesystem_AI_Origin/Support.luau](ServerScriptService/Firesystem_AI_Origin/Support.luau) (~576 LOC - Module)


* Section 4 – **Spatial Queries & Raycasting** - [ReplicatedStorage/FiresystemSpatialQueries.luau](ReplicatedStorage/FiresystemSpatialQueries.luau) (~121 LOC - Module)


* Section 5 – **Client NPC Reconstruction** - [StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau](StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau) (~694 LOC - Local Script)


* Section 6 – **NPC Configuration Database** - [ReplicatedStorage/FireSystemNPC_DB.luau](ReplicatedStorage/FireSystemNPC_DB.luau) (~74 LOC - Module)


* Section 7 – **Projectile Visuals & Ballistics Client** - [StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau](StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau) (~1164 LOC - Local Script)


* Section 8 – **Object Pooling System** - [StarterGui/FireSystemVisualClient/Pool.luau](StarterGui/FireSystemVisualClient/Pool.luau) (~62 LOC - Module)


* Section 9 – **Server Weapon & Hit Validation** - [ServerScriptService/Weapon_Reciever/Weapon_Reciever.luau](ServerScriptService/Weapon_Receiver/Weapon_Receiver.luau) (~454 LOC - Server Script)



> [!NOTE]
> ## Roblox Client-Server Execution Model (Quick Overview/Reference)

>* **Server Scripts ('ServerScriptService'):** Authoritative backend processes running exclusively on Roblox servers. Clients are not able to read or modify this source code, making it the trusted security layer for autonomous NPC simulation, physics verification, and data processing.
>* **Local / Client Scripts ('StarterPlayerScripts' / 'StarterGui'):** Frontend processes that runs locally on each player's own device. Its responsible for real-time input handling, client-side NPC replication & interpolation, and rendering high-frequency projectile visuals at 60 or more FPS (Frames Per Second).
>* **ModuleScripts ('Module'):** Reusable, stateless or object-oriented libraries that are loaded via 'require()'. These modules executes functions in whatever environment that are called in (server or client), allowing shared replicated databases, shared math calculations, spatial queries, and serialization logic without code being duplicated.
>* **Shared/Replicated Container ('ReplicatedStorage'):** A synchronized directory accessible by both the server and client which houses shared modules, configuration settings/tables, and "RemoteEvents" (Networked RPC-Remote-Procedure-Call channels). "RemoteEvents" fall into different categories, the regular [remoteEvent](https://create.roblox.com/docs/reference/engine/classes/RemoteEvent) which involves security checks and data verification allowing for more secure data to be networked and the [unreliable remoteEvent](https://create.roblox.com/docs/reference/engine/classes/UnreliableRemoteEvent) which bypasses standard security checks and verification allowing for fast-paced networking for continuously changing features and functions.

## Sections

### Section 1 – **Autonomous NPC Core & State Engine**
**File:** [ServerScriptService/Firesystem_AI_Origin.luau](ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau) (~3203 LOC - Server Script)

**Role:** Acts as the central server-authoritative brain for all the autonomous NPCs, managing lifecycle spawning, behavior tree calculations, target tracking and computations, and tick-based network dispatch.

<br>

**Structure/In-Depth-Analysis:**

The "FireSystem" engine is the result of a multitude of changes and experimentations. The first model of the engine seen in [ServerStorage/OldReworkedScripts/Firesystem_AI](ServerStorage/OldReworkedScripts/Firesystem_AI/Firesystem_AI.luau) consisted of a server based autonomous NPC rendering. This model rendered, changed, and moved the NPC models on the server itself and replicated each of them to the client. The models, however, consisted of humanoids, Motor6D joints, positions, orientations, animations, visuals, and more which was constantly replicated to the client each frame. This costed these autonomous NPC an intense amount of both memory and network latency. ~100 of these autonomous NPCs caused Network ping/latency to skyrocket to 450-500ms+ and memory usage continued to climb 3,000 Megabytes+ (3.0 gigabytes). This model also lacked the ability to sustain multiple NPC behaviors.

The second model of the engine seen in [ServerStorage/OldReworkedScripts/Firesystem_AI_Origin1](ServerStorage/OldReworkedScripts/Firesystem_AI_Origin1/Firesystem_AI_Origin1.luau) consisted of the same server based autonomous NPC rendering, however the rendered model was not replicated to the client. Instead, this model used Bit Packing (process of squeezing data together into raw binary code, eliminating wasted space) combined with using Buffers (compact blocks of raw memory used to store binary data efficiently). Using these processes the server controlled what data was actually sent to the client. In this model the client was also finally involved in autonomous NPC functions to use the networked data to recreate the model on the Player's device. This model was extremely compact, and [used native code](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/d300a9d77d036dab0f2c8d1ce759ca423fd8fa87/ServerStorage/OldReworkedScripts/Firesystem_AI_Origin1/Firesystem_AI_Origin1.luau#L1) (CPU machine code), which is built into the Roblox engine. However, the main trade-off is increased memory usage due to the amount of machine code being stored for faster and efficient heavy math calculations and networking, this is why only files with intense calculations have the "--!native" tag while other low-end visual scripts don't, prioritizing memory versus efficiency. Despite all these optimizations the second model still failed to run ~100 autonomous NPCs efficiently, as they cause network ping/latency of around ~200-300ms+. This model also introduced the use of a behavior tree allowing for modular and unique NPC interactions such as grouping, vehicles, and projectiles.

Finally comes the most recent model of the [engine](ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau), which is currently used. It consists of both network packaging, client rendering of visuals with effects, and native code integration. However, this model unlike the others, does not consist of a server rendering of the NPC. Rather, the server renders ["chunky" blocks](Images/Hitbox_Showcase.png) that act as the hitboxes and rendering of the server NPCs to simulate their behavior. This eliminates calculations such as animations, joint positioning, and visual rendering, allowing for the engine to focus solely on pure math calculations like pathfinding, spatial hitbox calculations, projectile trajectories, behaviors, and NPC settings. This also eliminated the use of a "humanoid" on the server (which was extremely expensive to render and update) by replacing them with these "blocky hitboxes". This also meant that the client had to render animations, joint positioning, and visuals. This was done by sending raw byte data to the client to process from the server, but also using the server-client database (outlined in Section 6: NPC Configuration Database). All these optimizations allowed for more than ~200+ NPCs to run at a network ping/latency of around ~25-40ms with memory usage averaging ~1100-1300 Megabytes.

**An outline of the optimized engine and its process is presented below:**

The "FireSystem" engine first processes requests made by the [GameHandler](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/8019c0fbbf9c4a04d5b8061ae62d6f11772d0702/ServerScriptService/GameHandler/GameHandler.luau#L222-L225). After the engine receives and processes the request it then [initiates](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/fdc17efa6ad232d6bae50fc73bac7c5360af7746/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L862-L949) an autonomous NPC with an assigned behavior from the request sent. The behavior is then sent into the [behavior tree](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/fdc17efa6ad232d6bae50fc73bac7c5360af7746/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L942-L946) which has unique functions assigned to different behaviors such as ["SpiderMech"](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/fdc17efa6ad232d6bae50fc73bac7c5360af7746/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L2199-L2421). Each tree behavior features a unique combat mechanic.

Take the cyborg for example, it uses a pattern based [combat system](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/5b5cb9e93945030aefd758369f0dc9dea519840a/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L2005-L2103). In this [pattern](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/5b5cb9e93945030aefd758369f0dc9dea519840a/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L2039-L2058) you see it throw 10 iterations of left-and-right fireballs followed up with huge [area-of-effect flame zone](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/5b5cb9e93945030aefd758369f0dc9dea519840a/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L2068-L2095) that damages players within it slowly by calculating the magnitude of the distance between the cyborg and player. Throughout all these patterns the behavior tree is [networking data](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/5b5cb9e93945030aefd758369f0dc9dea519840a/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L2064-L2066) to the client to [replicate the simulated combat mechanics](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/5b5cb9e93945030aefd758369f0dc9dea519840a/StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau#L336-L437) identified by serial id and variant type provided by the data.

The core engine also is powered by a [pathfinding movement function](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/c7ddb614fb3a4908817bbc8635b8e9c20e10fe68/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L96-L266) that calculates and tracks where the player is using the **NPC Combat & Pathfinding Helper (Section 3)** as well as **Spatial Queries & Raycasting (Section 4)**.

The "FireSystem" engine, however, not only handles behavioral features, but networking features such as packing NPC data to be sent to the client, this takes off stress/load from the server for rendering high-poly models, animations, and visual effects creating better performance. This first features NPCs being [serialized into an object-oriented table](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/c7ddb614fb3a4908817bbc8635b8e9c20e10fe68/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L717-L819) which is then parsed through by a [bit-packing function](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/c7ddb614fb3a4908817bbc8635b8e9c20e10fe68/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L655-L715) that turns hundreds of bytes of data into mere 5 bytes per NPC, as well as [updating a replicated database](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/c7ddb614fb3a4908817bbc8635b8e9c20e10fe68/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L666-L693) (this features important values such NPC health, loadout, and behavior type). This happens every [server-tick](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/8e1cf8ec7ba208cfa6e1b408fa350bd93abdd18b/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L3756-L3811) request, and the returned bit-packed data is networked to the client via an unreliable RPC. An unreliable RPC is chosen because it allows for fast networking bandwidth as it bypasses standard security checks (which are unnecessary as data is going from the server to each client directly, the server is not receiving data through this RPC), and the data is dropped if the request ultimately fails without it trying to send the data again and again causing memory leaks. However reliable RPCs are used when the client is trying to communicate with the server in cases such as weapon firing, data retrieval, etc.

<br>

### Section 2 – **Binary Buffer Serialization**
**File:** [ReplicatedStorage/SerializationLibrary.luau](ReplicatedStorage/SerializationLibrary.luau) (~38 LOC - Module)

**Role:** Compresses NPC state tables into compact binary buffers for network transmission and reconstructs them on the client.

<br>

**Structure/In-Depth-Analysis:**

The Serialization Library module compresses and translates given data into raw binary code packed into buffers as "bytes". Main packing functions can be found highlighted [here](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/935bb63774604d5a3cee11b69bccc77e803eb16a/ReplicatedStorage/SerializationLibrary.luau#L3-L23). Each of these networked packages of the server tick requests consists of [positional bytes](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/935bb63774604d5a3cee11b69bccc77e803eb16a/ReplicatedStorage/SerializationLibrary.luau#L17-L23). Each of these positional bytes is allocated based on what the engine is constrained to which is 32 bits. Each bit is dispersed in the following values: [Y-Coordinates (8 bits), X-Coordinates (12-bits), and Z-Coordinates (12-bits)](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/935bb63774604d5a3cee11b69bccc77e803eb16a/ReplicatedStorage/SerializationLibrary.luau#L25-L27). 8 Bits is limited to a range of 0-255 and 12 bits is limited to 0-4095. Another constrained limit is the fact that these bits are unsigned value, meaning that they are strictly **positive** numbers. These limitations are held to decrease the number of bytes an NPC uses which is 4-bytes is this case or 32 bits (the additional 1 byte comes from [packing orientation angles](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/3b0b78c84e346b2af7e61855476a416281dacf7e/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L708-L709) into 8 bits totalling to 5 bytes per NPC) this allows more autonomous NPCs to be active at once and more data to be networked without memory leaks or overload.

In summary the Y-value is constrained to a range of +0-255 studs (or 71.4 meters tall) and the X-Z values are constrained to a range of +0-4095 studs (1,146.6 meters or 1.1466 kilometers), allowing for more autonomous NPCs to be active while reducing memory leaks/overloads. (Note: 1 stud ~ 0.28 meters).

The module also is shared by the server and client, so both sides can access and use the functions to [pack data](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/935bb63774604d5a3cee11b69bccc77e803eb16a/ReplicatedStorage/SerializationLibrary.luau#L17-L23) by the server, and for the client to [unpack that data](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/935bb63774604d5a3cee11b69bccc77e803eb16a/ReplicatedStorage/SerializationLibrary.luau#L24-L29).

<br>

### Section 3 – **NPC Combat & Pathfinding Helper**
**File:** [ServerScriptService/Firesystem_AI_Origin/Support.luau](ServerScriptService/Firesystem_AI_Origin/Support.luau) (~576 LOC - Module)

**Role:** Evaluates heavy geometric computations, pathfinding functions, and combat utility calculations from the main autonomous loop to keep the core state engine modular and maintainable.

<br>

**Structure/In-Depth-Analysis:**

The NPC Combat & Pathfinding Helper module is designed to make the autonomous-npc-server-engine more modular. The module offers [distance verification or player tracking](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/a0108e0212117eaeca7fd442dc1c338338d2ed4c/ServerScriptService/Firesystem_AI_Origin/Support.luau#L584-L632) (to see if something is in range), [raycast verification](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/a0108e0212117eaeca7fd442dc1c338338d2ed4c/ServerScriptService/Firesystem_AI_Origin/Support.luau#L103-L161) (line-of-sight), [Autonomous NPC priority distance]([https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/a0108e0212117eaeca7fd442dc1c338338d2ed4c/ServerScriptServic](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/a0108e0212117eaeca7fd442dc1c338338d2ed4c/ServerScriptService/Firesystem_AI_Origin/Support.luau#L46-L70)) (Ex. The ten closest NPC to target becomes active, while others become inactive), [In-range position](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/a0108e0212117eaeca7fd442dc1c338338d2ed4c/ServerScriptService/Firesystem_AI_Origin/Support.luau#L162-L174) (Checks what is the closest thing in range. Ex. Checkpoints, target, and more), [distance checking](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/a0108e0212117eaeca7fd442dc1c338338d2ed4c/ServerScriptService/Firesystem_AI_Origin/Support.luau#L71-L88) (used to check if there are targets in range), and [buffer serialization](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/a0108e0212117eaeca7fd442dc1c338338d2ed4c/ServerScriptService/Firesystem_AI_Origin/Support.luau#L19-L45) for [networking NPC health](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/a0108e0212117eaeca7fd442dc1c338338d2ed4c/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L3800) to the client.


<br>

### Section 4 – **Spatial Queries & Raycasting**
**File:** [ReplicatedStorage/FiresystemSpatialQueries.luau](ReplicatedStorage/FiresystemSpatialQueries.luau) (~121 LOC - Module)

**Role:** Shared geometric query engine used by both the server and client for ballistic calculations, collision detection, and spatial awareness.

<br>

**Structure/In-Depth-Analysis:**

The Spatial Queries & Raycasting module is used for hit detection, spatial culling, and projectile calculations, this module handles heavy calculations while providing accurate hit/projectile simulations with spatial culling to cut back on network latency.

The hit detection combines projectile calculations to mimic a ["simulated-projectile"](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/08228a7c152871eecd01112ef8d0abd0ed39ff9c/ReplicatedStorage/FiresystemSpatialQueries.luau#L57-L91), the module also features [block-casting](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/08228a7c152871eecd01112ef8d0abd0ed39ff9c/ReplicatedStorage/FiresystemSpatialQueries.luau#L92-L136) where instead of a straight line detection, it checks an entire area carved out around the line (like a block).

These functions are shared by the server and client. The server uses the functions for its own mathematical "simulated world", and the client uses the function to replicate those mathematical calculations to render the visuals itself without putting any additional server-load.

The client also uses [spatial culling](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/08228a7c152871eecd01112ef8d0abd0ed39ff9c/ReplicatedStorage/FiresystemSpatialQueries.luau#L7-L25) provided by the module in order to reduce network latency and response from the client by checking if the player is near a "simulated" projectile and if the player is not, it will not visually render the projectile.

<br>

### Section 5 – **Client NPC Reconstruction**
**File:** [StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau](StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau) (~694 LOC - Local Script)

**Role:** Reconstructs and interpolates server-simulated NPC data on each of the clients (player's local device) workspace from incoming binary packages.

<br>

**Structure/In-Depth-Analysis:**

The client first [receives the networked package](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/d18068952963795a71e70b36c51899699287c94e/StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau#L479) from the server. It then checks the updated binary active string from the [server](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/d18068952963795a71e70b36c51899699287c94e/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L3802), which is received as a [separate package](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/d18068952963795a71e70b36c51899699287c94e/StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau#L169-L173). This package mainly tells the client, once unpacked, what NPCs are currently [active](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/d18068952963795a71e70b36c51899699287c94e/StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau#L505) and which aren't based on the position of the binary string and if [its 1 (Active) or 0 (In-active)](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/d18068952963795a71e70b36c51899699287c94e/StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau#L470-L473). This binary string is [awaited for by the client](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/d18068952963795a71e70b36c51899699287c94e/StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau#L498) as well in order to determine what NPCs are active and inactive to accurately update the client visuals, as in-active NPCs are culled (removed) from the given data which may cause overlap if an inactive NPC accidentally gets updated instead of an active NPC due to delay in health checking or data overlap.

After all the NPCs are determined and indexed by level of activity, [the client can start parsing and updating/rendering the visuals for the client](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/d18068952963795a71e70b36c51899699287c94e/StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau#L544-L811).

The client also has a fail-safe where the client simulated world falls behind of the server, which in this case the client (instead of moving the NPC) [teleports/updates its position instantly](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/d18068952963795a71e70b36c51899699287c94e/StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau#L612-L622) after the server's simulated NPC position is has a great distance from the position of the clients rendered world. This prevents any obstacles which may have gotten in the way of the client rendered visuals due to latency.


<br>

### Section 6 – **NPC Configuration Database**
**File:** [ReplicatedStorage/FireSystemNPC_DB.luau](ReplicatedStorage/FireSystemNPC_DB.luau) (~74 LOC - Module)

**Role:** Centralized, data-driven registry table that defines weapon loadouts, NPC health tracking, and behavior parameters.

<br>

**Structure/In-Depth-Analysis:**

The NPC Configuration Database is a shared modular database between the server and the client. Its main usage is for allowing more data to be shared from the server to the client without compromising memory leaks, network latency, and optimization. While other packages like orientation, position, and NPC activity is packed into raw bytes of data to be sent in real-time, this database is a storage for settings [like health, NPC behavior, and loadout assembly](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/b8a27aa2f810246aade0cc603d2adcc8fbd981d9/ReplicatedStorage/FireSystemNPC_DB.luau#L9-L19). These are things that should not be sent every server tick as they are not updated or changed as often to not being changes at all sometimes, hence is why it is shared in a server-client database while the other packages are sent at every server tick because of constant updates that cannot be captured by the database instantly causing calculations, numbers, and simulations to lag-behind the server's.

<br>

### Section 7 – **Projectile Visuals & Ballistics Client**
**File:** [StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau](StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau) (~1164 LOC - Local Script)

**Role:** Renders responsive first-person/third-person weapon mechanics, projectile tracers, unique projectile behaviors/visuals, and impact visual effects locally using an object pooling module to reuse rendered items effectively.


<br>

**Structure/In-Depth-Analysis:**

The Projectile Visuals & Ballistics Client handles all simulated projectile visuals on the client. This client engine allows for not only rendering on the client itself but removes the need for the server to render projectiles itself allowing for better performance for the server to handle autonomous NPC behaviors much efficiently by taking of server-load.

The client first [receives](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/368ced06f44b63ca5f13e9ec143c8246ca0ae26e/StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau#L996-L1027) the [networked package](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/368ced06f44b63ca5f13e9ec143c8246ca0ae26e/ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau#L1059) from the server across different behaviors. The client then [categorizes and uses its **own** visual rendering behavior tree](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/368ced06f44b63ca5f13e9ec143c8246ca0ae26e/StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau#L1021-L1024) to [call certain visuals/behaviors accordingly to the corresponding NPC weapon and type](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/368ced06f44b63ca5f13e9ec143c8246ca0ae26e/StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau#L336-L437). The behavior tree allows for a modular visual client that can render a wide variety of visual effects, projectiles, and more. This modularity is to make it easier to add more unique NPC behaviors in the future.

The client allows handles real-time inputs from the player such as [weapon firing](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/368ced06f44b63ca5f13e9ec143c8246ca0ae26e/StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau#L1120-L1218) which is then processed, verified, and sent to the client back with hit detection by the Server Weapon & Hit Validation (Section 9).

One of the main problems encountered with a system like this is the server validation which acts as the middle messenger causing delays for the player who fires the weapon themselves. The rendering of the visuals is delayed for the player firing the weapon due to the server validation middle-messenger to verify. in order to remedy this, the server validation and rendering is asynchronous (two different processes) for the player firing the weapon (other players will still need the server validation before rendering). When the player fires their weapon, on their client-side two events fires: [Rendering](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/368ced06f44b63ca5f13e9ec143c8246ca0ae26e/StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau#L1156) and [server networking](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/368ced06f44b63ca5f13e9ec143c8246ca0ae26e/StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau#L1154) (both separately). This allows the player to have faster rendering without delay which can cause visuals to be out-of-order or not in sync in other words.

In addition to visual rendering, one of the other problems was memory overload/leaks. As visuals are constantly created, processed, used, and then finally destroyed. As a result, over 1,000+ projectile visuals go through this cycle causing memory spikes due to Roblox's delayed garbage collection cycles and sometimes the visuals are not *fully* destroyed as they stay in the memory due to errors, or overload. This is where object pooling comes into play. This database-like structured system [stores and reuses visuals on request (pool:get & pool:release)](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/368ced06f44b63ca5f13e9ec143c8246ca0ae26e/StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau#L961-L975) and only creates new visuals when all other visuals are currently unavailable (in-use), this is combined with [spatial culling](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/368ced06f44b63ca5f13e9ec143c8246ca0ae26e/StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau#L847-L849) so only projectiles that are in view are rendered.

<br>

### Section 8 – **Object Pooling System**
**File:** [StarterGui/FireSystemVisualClient/Pool.luau](StarterGui/FireSystemVisualClient/Pool.luau) (~62 LOC - Module)

**Role:** Recycles high-frequency projectile tracers, unique projectile models, and visual effects instead of repeatedly initiating and destroying instances which risks memory leaks.

<br>

**Structure/In-Depth-Analysis:**

The Object Pooling System is a database-like client module that stores and reuses visual effects instead of creating and destroying instances constantly each second causing memory leaks/overload due to Roblox's delayed garbage collection cycle. The system consists of a request and release cycle where used visuals are released by the client back into the "pool" or "database" which can be requested again using pool:Get(type). In the case where the database does not have any available instances to be used on request, it will create another instance/visual which is added to the "pool".

One of the main tradeoffs of using an object pooling system is memory usage as you are not *clearing* the memory of the instances, rather you are keeping them stored but rendering and un-rendering (culling) them on use. However, paired with spatial culling (where the client only renders visual effects that are near it only) it can reduce the number of instances needed to be stored and created. Currently, based on metrics, memory use averages ~1100-1300 MB (Megabytes) for the client, which is in range (of 800-2000 Megabytes) for the amount of memory a typically Roblox game uses based on size and scale of the game.

<br>

### Section 9 – **Server Weapon & Hit Validation**
**File:** [ServerScriptService/Weapon_Reciever/Weapon_Reciever.luau](ServerScriptService/Weapon_Receiver/Weapon_Receiver.luau) (~454 LOC - Server Script)

**Role:** Acts as the authoritative security gatekeeper for all player weapon usage, reloading, and hit detection through spatial/server validation.

<br>

**Structure/In-Depth-Analysis:**

The Server Weapon & Hit Validation first [receives](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/91aa88322e6355a8b9abcc7021bb862adb669505/ServerScriptService/Weapon_Receiver/Weapon_Receiver.luau#L469-L471) a networked package from the client player that fired a weapon. It then parses it through a function which [checks ammo, mags, and reloading status validating](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/91aa88322e6355a8b9abcc7021bb862adb669505/ServerScriptService/Weapon_Receiver/Weapon_Receiver.luau#L364-L409) those parameters before [simulating a projectile hit-detection](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/91aa88322e6355a8b9abcc7021bb862adb669505/ServerScriptService/Weapon_Receiver/Weapon_Receiver.luau#L463). Once the parameters are passed, the server simulates its own hit-detection and [sends all the other client networked packages](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/91aa88322e6355a8b9abcc7021bb862adb669505/ServerScriptService/Weapon_Receiver/Weapon_Receiver.luau#L462) consisting of projectile velocity, direction, and position which is rendered visually on the client asynchronously with the server simulation. The server simulations uses a series of [callbacks and constantly updating functions](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/91aa88322e6355a8b9abcc7021bb862adb669505/ServerScriptService/Weapon_Receiver/Weapon_Receiver.luau#L283-L349) to keep track of the projectile. Once the server hits or detects the ray to hit something, it will check if it hit an autonomous NPC and reduce its health.

One of the main problems pertaining to this server-hit-validation functionality is the fact that the server does not have a rendered visual in the Workspace, rather it has a simulated world that is constantly updating models stored in the ServerStorage (only visible to the server). This causes two worlds to be in parallel that needs to be checked. As a projectile might hit a wall in the workspace, but in the simulated server world it could've actually hit an NPC before it even hit the wall. This is where the [Firesystem-raycast-service module](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/main/ServerScriptService/Weapon_Receiver/FiresystemRayCastService.luau) comes in. The module when used ([FireSystemSpatialQueries.FireProjectileRayCastServer()](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/91aa88322e6355a8b9abcc7021bb862adb669505/ServerScriptService/Weapon_Receiver/Weapon_Receiver.luau#L463)) checks from every rendered frame of delta time (change in time) of where the projectile is and should be while [firing small sectional raycasts in between each frame](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/91aa88322e6355a8b9abcc7021bb862adb669505/ServerScriptService/Weapon_Receiver/FiresystemRayCastService.luau#L72-L101) until the projectile hits something. By separating these raycasts into small sections it allows for the server to verify if there is an autonomous NPC in the crossfire by [checking](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/91aa88322e6355a8b9abcc7021bb862adb669505/ServerScriptService/Weapon_Receiver/FiresystemRayCastService.luau#L25-L58) a certain box range of values using the [server's NPC simulated hitbox sizes](https://github.com/shivampatel-dev0001/roblox-modular-autonomous-npc-ballistics-engine/blob/91aa88322e6355a8b9abcc7021bb862adb669505/ServerScriptService/Weapon_Receiver/FiresystemRayCastService.luau#L88-L93). All this allows for a parallel check to be possible while being as accurate as possible. Some inaccuracies are possible, but are minimal due to the amounts of small segmented rays.


<br>


>[!IMPORTANT]
>## Development History & Version Control
>Strike Zero was engineered iteratively inside Roblox Studio across **4,000+ saved versions** before exporting the '.luau' codebase to GitHub for review.

>**[View version history](Version_History/Version_History.md)** for more context.

<br>

>*ALL ADDITIONAL SUPPORTING SERVER, CLIENT, DATASTORE, AND ANIMATION SCRIPTS FOR STRIKE ZERO ARE INCLUDED [HERE](Version_History/Hierarchy_Overview.md) IN ORDER.*

