#Aces Explanation

## What are Aces?

Aces are a way to get if a person is allowed to do something without the regular ESX Group Stuff, you can add it like such in your server.cfg:

add_ace group.admin "i.am.awesome" deny

in this example you remove the ace i.am.awesome from the group admin

add_ace group.moderator "i.am.awesome" allow

in this example. you give the group admin the ace i.am.awesome.

instead of group.admin you can use identifiers like such:

add_ace identifier.steam:110000112345678 "i.am.awesome" allow

this will give the ace i.am.awesome to the player with the steam id 110000112345678

add_ace identifier.license:123456789 "i.am.awesome" allow

this will give the ace i.am.awesome to the player with the license 123456789

add_ace identifier.discord:123456789 "i.am.awesome" allow

this will give the ace i.am.awesome to the player with the discord id 123456789

add_ace identifier.ip:192.168.0.1 "i.am.awesome" allow

this will give the ace i.am.awesome to the player with the ip 192.168.0.1

aces are deny by default

[More Explanation is found here](https://forum.cfx.re/t/basic-aces-principals-overview-guide/90917)

this was implemented because groups are not saved groupwide. so if you want to give a player a certain ace you can do it like this and they will keep the rights through multiple characters and dont have to get the rights again for each character they create

## What Aces can you use in MyMultichar?

- myMultichar.IsAdmin
- myMultichar.OpenPedMenu
