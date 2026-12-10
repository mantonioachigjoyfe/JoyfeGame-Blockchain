JoyfeGame — Ecosistema de Juego Descentralizado en Ethereum (Sepolia)

Proyecto de desarrollo e integración de contratos inteligentes en **Solidity** desplegados y verificados sobre la red de pruebas **Ethereum Sepolia Testnet**. El sistema implementa control de acceso mediante lista blanca (`JoyfeWhitelist`), un token utilitario ERC-20 (`JoyfeToken`) y la lógica principal de registro, compra de tokens y tienda de ítems (`JoyfeGame`).


Arquitectura de Contratos y Direcciones Desplegadas

* **Red de despliegue:** Ethereum Sepolia Testnet (`Chain ID: 11155111`)
* **Cuenta Propietaria (`owner`):** `0x04C43c50168170Cc91B72a8629427E7D256c152F`
* **Cuenta Jugador A (pruebas funcionales):** `0x68420180A0a7f621d254de1d2B1213dc59c04d0D`

| **`JoyfeWhitelist`** | `0x87E8...` *(completar con dirección íntegra)* | Gestión de estados de acceso (`Pendiente`, `Permitido`, `Baneado`). |
| **`JoyfeToken` (`JOY`)** | `0x695Edf2F1f413a37018741622db58828F904a07e` | Token ERC-20 con acuñación restringida al contrato principal (`onlyMinter`). |
| **`JoyfeGame`** | `0x72b70007519213F5CFaC9597e01dC49561501DD1` | Lógica central: registro de jugadores, venta de tokens `JOY` por ETH y tienda de ítems. |


Evidencias de Despliegue y Verificación

01 = Compilación de `JoyfeWhitelist`, `JoyfeToken` y `JoyfeGame` en Remix IDE | ![D01](Evidencias/D01_compilacion_remix.png) |
02 = Despliegue de `JoyfeWhitelist` en Sepolia | ![D02](Evidencias/D02_deploy_whitelist.png) |
03 = Despliegue de `JoyfeToken` en Sepolia | ![D03](Evidencias/D03_deploy_token.png) |
04 = Despliegue de `JoyfeGame` en Sepolia | ![D04](Evidencias/D04_deploy_game.png) |
05 = Enlace de permisos entre contratos (`setJoyfeGame` y `setMinter`) | ![D05](Evidencias/D05_enlace_permisos.png) |
06 = Código fuente de `JoyfeWhitelist` verificado en Sepolia Etherscan | ![D06](Evidencias/D06_etherscan_whitelist.png) |
07 = Código fuente de `JoyfeToken` verificado en Sepolia Etherscan | ![D07](Evidencias/D07_etherscan_token.png) |
08 = Código fuente de `JoyfeGame` verificado en Sepolia Etherscan | ![D08](Evidencias/D08_etherscan_game.png) |


Pruebas Funcionales y de Seguridad (`F-01` a `F-10`)

F-01 = Autorización del Jugador A en la whitelist por el propietario | Estado cambiado a `Permitido` | ![F01](Evidencias/F01_whitelist_autorizar.png) |
F-02 = Intento de registro desde cuenta no autorizada (Jugador B) | Reversión por control de whitelist | ![F02](Evidencias/F02_rechazo_sin_whitelist.png) |
F-03 = Registro del Jugador A en `JoyfeGame` | Jugador registrado correctamente | ![F03](Evidencias/F03_registro_jugador.png) |
F-04 = Compra de tokens `JOY` enviando `0.01 ETH` (`comprarJoy`) | Acuñación de `5 JOY` (`5000000000000000000` wei) | ![F04](Evidencias/F04_compra_tokens.png) |
F-05 = Creación del ítem `"Espada Legendaria"` (`2 JOY`, stock `3`) por `owner` | Ítem registrado con ID `1` | ![F05](Evidencias/F05_crear_item.png) |
F-06 = Intento de compra de ítem sin `approve` previo en `JoyfeToken` | Reversión `ERC20InsufficientAllowance` | ![F06](Evidencias/F06_rechazo_sin_approve.png) |
F-07 = Aprobación de gasto (`approve`) y compra exitosa del ítem ID `1` | Saldo reducido a `3 JOY` y stock a `2` | ![F07](Evidencias/F07_compra_item_ok.png) |
F-08 = Intento de compra superior al stock disponible (`5` unidades) | Reversión por stock insuficiente | ![F08](Evidencias/F08_rechazo_sin_stock.png) |
F-09 = Baneo del Jugador A (`banearJugador`) y bloqueo de compras | Estado `Baneado` y rechazo de operaciones | ![F09](Evidencias/F09_baneo_y_bloqueo.png) |
F-10 = Llamada a `crearItem` desde cuenta no propietaria | Reversión `OwnableUnauthorizedAccount` | ![F10](Evidencias/F10_rechazo_only_owner.png) |