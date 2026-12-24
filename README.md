# Project Title: Strike Zero

**Author:** Shivam Patel

Copyright (c) 2026 Shivam Patel. All Rights Reserved.

**Project Status:** Core engine, custom binary serialization, 3D ballistics, and multi-rig framework completed; content/map is still in progress.

## Architecture Overview
Strike Zero is a server-authoritative autonomous NPC behavior or rule-based combat NPC-engine game that utilizes 3D projectile physics engine, bitpacked network replication, and custom tree behaviors engineered in Luau for Roblox. Ultimately the server-hierarchy infrastructure is aimed to eliminate severe network latency (>1,000 ms lag spikes) caused by Roblox’s default instance replication during multi-agent stress test. I replaced the standard replication with custom byte-level buffer serialization (which uses binary code) to structure large packets of data into smaller packets of raw bytes to be networked to the client for visual reconstruction, reducing state network ping to around ~25-26 ms.

## Module Index & Data Flow Overview

•	Section 1 – **Autonomous NPC Core & State Engine** - ServerScriptService/Firesystem_AI_Origin.luau (~3203 Lines of Code) [Server Script]: [File Directory](ServerScriptService/Firesystem_AI_Origin/Firesystem_AI_Origin.luau)


•	Section 2 – **Binary Buffer Serialization** - ReplicatedStorage/SerializationLibrary.luau (~38 Lines of Code) [Module]: [File Directory](ReplicatedStorage/SerializationLibrary.luau)


•	Section 3 – **NPC Combat & Pathfinding Helper** - ServerScriptService/Firesystem_AI_Origin/Support.luau (~576 Lines of Code) [Module]: [File Directory](ServerScriptService/Firesystem_AI_Origin/Support.luau)


•	Section 4 – **Spatial Queries & Raycasting** - ReplicatedStorage/FiresystemSpatialQueries.luau (~121 Lines of Code) [Module]: [File Directory](ReplicatedStorage/FiresystemSpatialQueries.luau)


•	Section 5 – **Client NPC Reconstruction** - StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau (~694 Lines of Code) [Local Script]: [File Directory](StarterPlayer/StarterPlayerScripts/FireSystem_NPC_Client_Handler.luau)


•	Section 6 – **NPC Configuration Database** - ReplicatedStorage/FireSystemNPC_DB.luau (~74 Lines of Code) [Module]: [File Directory](ReplicatedStorage/FireSystemNPC_DB.luau)


•	Section 7 – **Projectile Visuals & Ballistics Client** - StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau (~1164 Lines of Code) [Local Script]: [File Directory](StarterGui/FireSystemVisualClient/FireSystemVisualClient.luau)


•	Section 8 – **Object Pooling System** - StarterGui/FireSystemVisualClient/Pool.luau (~62 Lines of Code) [Module]: [File Directory](StarterGui/FireSystemVisualClient/Pool.luau)


•	Section 9 – **Server Weapon Validation & Hit Detection** - ServerScriptService/Weapon_Reciever/Weapon_Reciever.luau (~454 Lines of Code) [Server Script]: [File Directory](ServerScriptService/Weapon_Reciever/Weapon_Reciever.luau)


## Development History & Version Control
Strike Zero was engineered iteratively inside Roblox Studio across **4,000+ saved versions** before exporting the '.luau' codebase to GitHub for review.

**[View version history](Version_History/Version_History.md)** for more context.


*ALL ADDITIONAL SUPPORTING SERVER, CLIENT, DATASTORE, AND ANIMATION SCRIPTS FOR STRIKE ZERO ARE INCLUDED BELOW IN ALPHABETICAL ORDER.*

