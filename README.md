An Ashita v4 addon for HorizonXI that blocks fishing music so your zone BGM keeps playing while you fish.

Installation

Drop the `nofishing` folder into your `/addons/` directory, then load it in-game with `/addon load nofishing`

How It Works

The addon captures your zone's BGM when you zone in and overrides the fishing music channel with it. When you cast your line, the zone BGM continues playing instead of switching to the default fishing music.

Zone BGM is saved per zone, so after your first visit the addon works immediately on load without needing to zone again.

Commands

- `/nofishing` - Show current zone name and BGM ID. 

Notes

- The first time you visit a zone, you need to zone in once to capture its BGM it is then saved and will be applied automatically
  even if you reload the addon

- If /nofishing command shows 0 you will need to zone for it to capture the zones BGM being used or it will not work

- Adding /addon load to you default.txt in the scripts folder under "Custom user plugins and addons" section will allow it to 
  load before the zone BGM does so logging out/in near your fishing pool will be enough to read the current zone BGM.

- Works alongside nocombat and nomount without conflict

Credits

- Redbaren
- Inspired by nocombat (Thorny) and nomount (Thorny)
- Packet format referenced from SetBGM (Shinzaku / svanheulen)
