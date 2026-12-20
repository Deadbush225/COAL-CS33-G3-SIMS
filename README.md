# 8086 Sales & Inventory Management System

A console-based sales and inventory program written in 8086 assembly. It is
designed for DOS-compatible emulation and can be built and run on Windows with
the tools included in this repository.

## Run on Windows

1. From the repository folder, run:

   ```bat
   ./build.bat
   ```

   This assembles `src\main.asm`, links the program, and launches it in the
   bundled DOS emulator. The generated files are placed in `build\` (which is
   ignored by Git). Run the script from File Explorer or a Command Prompt.

The repository includes the assembler, linker, and DOS emulator in `bin\`, so
no separate assembler installation is needed for the `build.bat` workflow.

### Run with emu8086

If you already have emu8086 installed, open `src\main.asm` in its editor and
use **Emulate** or **Run**. The program uses DOS `INT 21h` input/output
services.

## Using the program

Choose an option by entering one digit at the menu:

1. **Add New Product Item** — Add a code, name, price, and starting stock.
2. **Restock / Update Inventory** — Find a product by code and add stock or
   change its unit price.
3. **Process POS Sale Transaction** — Enter a product code and quantity, then
   enter cash tendered. A flat 100-unit discount applies when the subtotal is
   at least 1,000; the program displays the change and updates inventory.
4. **View Inventory & Low-Stock Alerts** — List products and flag stock of 5
   units or fewer.
5. **View Daily Sales Summary** — Show units sold and net revenue per product,
   along with the totals.
6. **Exit Program** — Return to the DOS emulator.

Product codes must be 100–9999, names 1–19 characters, and unit prices
10–5000. The inventory holds up to 10 products, and stock is limited to 255
units per product.

## Starting data

The program starts with five sample products and existing daily sales totals.
Changes are held in memory only: exiting and launching the program again
restores the original sample data.

## Project files

- `src\main.asm` — 8086 assembly source.
- `build.bat` — Windows build-and-run script.
- `bin\` — Bundled assembler, linker, and DOS emulator.

