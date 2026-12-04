-- after/lsp/ (not lsp/): merges after nvim-lspconfig's defaults, so these keys win
-- C/C++ for QMK keymaps. clangd needs a compile_commands.json for QMK's headers
-- (quantum.h, keycodes…): :Qmk compiledb makes one.
return {
    cmd = {
        "clangd",
        "--header-insertion=never",   -- don't add #includes behind your back
        "--completion-style=detailed",
        -- let clangd ask QMK's cross compilers for their system headers
        "--query-driver=**/avr-gcc,**/arm-none-eabi-gcc",
    },
}
