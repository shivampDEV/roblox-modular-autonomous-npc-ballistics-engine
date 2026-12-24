# Project Title: Strike Zero

**Author:** Shivam Patel

Copyright (c) 2026 Shivam Patel. All Rights Reserved.

**Project Status:** Core engine, custom binary serialization, 3D ballistics, and multi-rig framework completed; content/map is still in progress.

## Architecture Overview
Strike Zero is a server-authoritative autonomous NPC behavior or rule-based combat NPC-engine game that utilizes 3D projectile physics engine, bitpacked network replication, and custom tree behaviors engineered in Luau for Roblox. Ultimately the server-hierarchy infrastructure is aimed to eliminate severe network latency (>1,000 ms lag spikes) caused by Roblox’s default instance replication during multi-agent stress test. I replaced the standard replication with custom byte-level buffer serialization (which uses binary code) to structure large packets of data into smaller packets of raw bytes to be networked to the client for visual reconstruction, reducing state network ping to around ~25-26 ms.

```mermaid
flowchart LR
GameRequests[Game requests an Autonomous NPC] --> ProcessReq[Server engine renders a low-poly NPC model based on type and settings];
ProcessReq --> StateEngine[Requested NPC initiates its corresponding tree behavior, simulating movement and combat.];
State Engine --> BinaryMod[Binary module packages and serializes positional data into raw bytes] --> ServerTick[Server initiated tick sends an updated package each tick to the client];
```

## Module Index & Data Flow Overview

•	Section 1 – **Autonomous NPC Core & State Engine** - [ServerScriptService/Firesystem_AI_Origin.luau](ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau) (~3203 LOC - Server Script)


•	Section 2 – **Binary Buffer Serialization** - [ReplicatedStorage/SerializationLibrary.luau](ReplicatedStorage/SerializationLibrary.luau) (~38 LOC - Module)


•	Section 3 – **NPC Combat & Pathfinding Helper** - [ServerScriptService/Firesystem_AI_Origin/Support.luau](ServerScriptService/Firesystem_AI_Origin/Support.luau) (~576 LOC - Module)


•	Section 4 – **Spatial Queries & Raycasting** - [ReplicatedStorage/FiresystemSpatialQueries.luau](ReplicatedStorage/FiresystemSpatialQueries.luau) (~121 LOC - Module)


•	Section 5 – **Client NPC Reconstruction** - [StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau](StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau) (~694 LOC - Local Script)


•	Section 6 – **NPC Configuration Database** - [ReplicatedStorage/FireSystemNPC_DB.luau](ReplicatedStorage/FireSystemNPC_DB.luau) (~74 LOC - Module)


•	Section 7 – **Projectile Visuals & Ballistics Client** - [StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau](StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau) (~1164 LOC - Local Script)


•	Section 8 – **Object Pooling System** - [StarterGui/FireSystemVisualClient/Pool.luau](StarterGui/FireSystemVisualClient/Pool.luau) (~62 LOC - Module)


•	Section 9 – **Server Weapon & Hit Validation** - [ServerScriptService/Weapon_Reciever/Weapon_Reciever.luau](ServerScriptService/Weapon_Reciever/Weapon_Reciever.luau) (~454 LOC - Server Script)


## Development History & Version Control
Strike Zero was engineered iteratively inside Roblox Studio across **4,000+ saved versions** before exporting the '.luau' codebase to GitHub for review.

**[View version history](Version_History/Version_History.md)** for more context.

## Sections

*ALL ADDITIONAL SUPPORTING SERVER, CLIENT, DATASTORE, AND ANIMATION SCRIPTS FOR STRIKE ZERO ARE INCLUDED BELOW IN ALPHABETICAL ORDER.*

