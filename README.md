# Client To-do v2

A personal to-do list for Don't Starve Together. It runs only on your client, so each player keeps their own list and the server does not need the mod.

## Installation

Copy the `todo-client-v2` folder into your game's `mods` folder, then enable **Client To-do v2** in the Mods screen.

## Usage

- **Toggle key** (default **L**) shows or hides the window. It does nothing while you are typing or while another screen, such as chat or the console, is open.
- **Add an item:** click the input field at the top and type. Press **Enter** or click **Add**.
- **Tick an item:** click the `[ ]` box. Click it again to untick.
- **Delete an item:** click the **x** button.
- **Move the window:** drag the header with the title.
- **Change pages:** use the arrows at the bottom. The number between them shows the current page.

### Managing items with console commands

You can manage the list without using the mouse.

1. Press **~** (the key above Tab) to open the console.
2. Type a command and press **Enter**.

| Command | Action | Example |
|---|---|---|
| `todo_add("text")` | Add a new item at the end of the list | `todo_add("Buy milk")` |
| `todo_done(n)` | Tick item `n`, or untick it if it is already ticked | `todo_done(2)` |
| `todo_del(n)` | Delete item `n` | `todo_del(1)` |

Notes:

- Put the text for `todo_add` in double quotes. Thai and other non-English text also works.
- `n` is the item's position in the whole list, starting at 1. It is not the position on the current page. For example, item 4 is still `todo_done(4)` even if it is on page 2.
- If no item has that number, the command does nothing.
- The window updates right away if it is open. If it is closed, open it with the toggle key to see the change.

## Settings (Mods screen)

| Setting | Options | Default |
|---|---|---|
| Toggle key | L, K, J, O, P, U, Y, F5, F6, F7 | L |
| Items per page | 3, 4, 5, 6, 8, 10 | 3 |
| Window size | Small (0.8), Normal (1), Large (1.2), Extra large (1.4) | Normal |
| Paper opacity | 30%, 50%, 75%, 100% | 100% |

Changes take effect after you restart the game or reload the world.

## Notes

- Items are saved on your machine only.
- Each world has its own list. The surface and caves of the same world share it. Regenerating a world starts a new, empty list.
- Up to 50 items can be stored.
- The window follows the game's HUD scale, and the **Window size** setting multiplies that.
- The paper opacity setting changes only the frame and paper. Text and buttons stay fully visible.
- The **L** key is also a debug shortcut in the game's developer tools. Choose another key in the settings if you need it.
