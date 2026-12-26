name = "Individual To-do List"
description = "A personal client-side to-do list. Configure the toggle key, rows per page, size and opacity in the Mods screen.\n\nConsole commands (press ~ to open the console):\n  todo_add(\"text\")  -- add an item\n  todo_done(n)  -- tick or untick item n\n  todo_del(n)  -- delete item n\n\nn is the item number in the whole list, starting at 1, not the number on the current page."
author = "BotThice"
version = "1.0.0"
api_version = 10
dst_compatible = true
client_only_mod = true
all_clients_require_mod = false

-- Options shown in the Mods screen. Changes apply after restarting the game or reloading the world.
configuration_options = {
    {
        name = "toggle_key",
        label = "Toggle key",
        hover = "Press this key in-game (not while typing) to show or hide the window",
        options = {
            { description = "L", data = 108 },
            { description = "K", data = 107 },
            { description = "J", data = 106 },
            { description = "O", data = 111 },
            { description = "P", data = 112 },
            { description = "U", data = 117 },
            { description = "Y", data = 121 },
            { description = "F5", data = 286 },
            { description = "F6", data = 287 },
            { description = "F7", data = 288 },
        },
        default = 108,
    },
    {
        name = "rows",
        label = "Items per page",
        options = {
            { description = "3", data = 3 },
            { description = "4", data = 4 },
            { description = "5", data = 5 },
            { description = "6", data = 6 },
            { description = "8", data = 8 },
            { description = "10", data = 10 },
        },
        default = 3,
    },
    {
        name = "size",
        label = "Window size",
        options = {
            { description = "Small", data = 0.8 },
            { description = "Normal", data = 1 },
            { description = "Large", data = 1.2 },
            { description = "Extra large", data = 1.4 },
        },
        default = 1,
    },
    {
        name = "opacity",
        label = "Paper opacity",
        options = {
            { description = "30%", data = 0.3 },
            { description = "50%", data = 0.5 },
            { description = "75%", data = 0.75 },
            { description = "100%", data = 1 },
        },
        default = 1,
    },
}
