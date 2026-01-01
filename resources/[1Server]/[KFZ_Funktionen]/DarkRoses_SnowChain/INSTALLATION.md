## INSTALLATION GUIDE

### Dependencies:
Install our KQ_LINK resource if you don't have it installed already
- If you do have it installed, make sure its up-to-date (^1.13.0)

Follow the detailed guide here: https://docs.kuzquality.com/kq-link/kq-link-or-installation-guide

Github: https://github.com/Kuzkay/kq_link

⚠ Make sure that `kq_link` is started **before** this resource and named exactly `kq_link` !
___

### Step 1:
Put the folder into your resources folder

### Step 2:
The script should automatically create a new database table named `kq_snowchains_vehicles`. But if you want to be 100% safe. Import it manually from
`_installation/main_sql_import.sql`

### Step 3: (optional)
Add the items to your inventory/framework of choice.

If you want to use items which already exist on your server.
Feel free to do so by changing the item names in the config file

You can find the item templates and icons within the `_installation` folder

### Step 4:
Ensure the script in your `server.cfg` file.
```
ensure kq_snowchains
```

### Done
Enjoy the script

___

- https://docs.kuzquality.com/
- https://kuzquality.com/
- https://discord.gg/fZsyam7Rvz
