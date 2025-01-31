Certainly, here's a more formal and proper version of the readme:

### Welcome to the myMulticharV3 Readme

**myMulticharV3** is a Multichar System created by Luiis and Ludaro. It was initially implemented using NativeUI, and there are plans to transition to a more comprehensive NUI system in the near future.

# Understanding the System

## Commands

This system introduces new commands to enhance its functionality.

### /editmultichar [ID]

This command opens a NativeUI menu that allows comprehensive customization of characters, whether they belong to you or other users.

### /openpedmenu and /openpedmenuothers [ID]

These commands permit the opening of the ped menu, granted the appropriate permissions. It is also possible to open the ped menu for others without requiring their permission. However, please note that this action is a one-time event, and the menu will close when switching characters.

### /changelocation

With this command, you can view and change your current location from a list of available options.

### /setslots (IDENTIFIER) (SLOTS)

It's important to distinguish between the ID and the identifier. To use this command, you need the identifier, which can be found in your users' table under the "identifier" field. For example, "char1:3301e1e3a27b4df3980c6467edfd528d68" is an identifier (regardless of the character chosen). The "SLOTS" parameter specifies the number of slots you wish to assign.

### /resetslots (IDENTIFIER)

This command resets the character slots to the default value specified in the Config.

### /enablechar (IDENTIFIER) (CHARID)

This command allows you to enable a specific character. The usage is self-explanatory.

### /disablechar (IDENTIFIER) (CHARID)

Similar to the previous command, this one is used to disable a character.

## Additional Features

### Old-Mode

The "Old-Mode" is a feature that converts the menu from a list item to a dedicated item for each character. This design accommodates characters with unique names. Notably, camera settings and other customizations are preserved.

### Config.Locations

**Understanding Cam Coords**:

Cam Coords (Camera Coordinates) function are based on the following parameters:

- **X, Y, Z**: These values define the camera's position in the game or software, determining its location in the three-dimensional space. Adjust these values to position the camera as needed.

- **ROTX (Tilt Left/Right)** and **ROTY (Tilt Up/Down)**: These values control the camera's tilt angle. RotX adjusts the horizontal orientation, while RotY modifies the vertical alignment. These settings allow you to fine-tune the camera's perspective.

- **RotZ (Heading)**: This value controls the camera's orientation, usually measured in degrees. Adjust this value to change the direction in which the camera is pointing.

- **FOV (Field of View)**: FOV determines the amount of the game area or scene displayed on the screen. A higher FOV widens the field of view, while a lower FOV narrows it. Customize this value to alter the camera's field of view.

### Custom Identitys,

MyMulticharV3 Accepts custom Identitys, but they need to be modified because myMultichar needs to know when they are done.. either you make a repeat or a while loop in the Config.Functions.OpenIdentity and let it just wait (and make customidentity = false)
or you add the relog into your Identity, for an explanation i will take esx_identity.

we are going to add this event

```lua
 TriggerServerEvent("MyMultichar:relog")
```

when the identity is done, so that the person just relogs
in esx_identity this is.. in the client.lua on line 66 below these both

```lua
   ESX.ShowNotification(TranslateCap('thank_you_for_registering'))
            setGuiState(false)
```

so that it looks like this:

```lua
 ESX.ShowNotification(TranslateCap('thank_you_for_registering'))
setGuiState(false)
TriggerServerEvent("MyMultichar:relog")
```

if you need further help be free to ask in the myScripts discord!
https://discord.gg/75PXJk2S
