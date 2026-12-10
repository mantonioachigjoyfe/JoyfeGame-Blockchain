# Datos del despliegue

Red testnet: Sepolia
EOA del despliegue (owner): 0x04C43c50168170Cc91B72a8629427E7D256c152F

| Contrato | Address | Verificado (enlace) |
| :--- | :--- | :--- |
| JoyfeToken | 0x695Edf2F1f413a37018741622db58828F904a07e | https://sepolia.etherscan.io/address/0x695Edf2F1f413a37018741622db58828F904a07e |
| JoyfeWhitelist | 0x87E833D1C763953c72F3CB800dDe10085E09CDD1 | https://sepolia.etherscan.io/address/0x87E833D1C763953c72F3CB800dDe10085E09CDD1 |
| JoyfeGame | 0x72b70007519213F5CFaC9597e01dC49561501DD1 | https://sepolia.etherscan.io/address/0x72b70007519213F5CFaC9597e01dC49561501DD1 |

| Requisito | Prueba realizada | TX hash |
| :--- | :--- | :--- |
| F-1 | Autorización del Jugador A en la whitelist por el propietario | 0xf42774c52ca6b3d0addf080201d7b77c1f427f8819575af6ca3b94dbcd28fc60 |
| F-2 | Intento de registro desde cuenta no autorizada (Jugador B) | Revertido en gas estimation (sin TX minada) |
| F-3 | Registro del Jugador A en JoyfeGame | 0xa9931f26cbf8e4c11c53c0891f32152418b26883b6c83daa515ac5046c25c2c0 |
| F-4 | Compra de 5 JOY enviando 0.01 ETH (`comprarJoy`) | 0x2056439242a352e7d3960e8a52af4162aa7bf3f62d3dac1ee4c67bd1ab72e62c |
| F-5 | Creación del ítem "Espada Legendaria" (`crearItem`) | 0xdb4f5dee8fcbcb013318a2b65e7ed1aca32d20bd0ece6dab7c803680dacb85b6 |
| F-6 | Intento de compra de ítem sin `approve` previo | Revertido en gas estimation (`ERC20InsufficientAllowance`) |
| F-7 | Aprobación (`approve`) y compra exitosa del ítem ID 1 | 0x6be1c4b88e40827f47d3c86612a9c2903881eac9933bbb673a4fc09e9160f904 |
| F-8 | Intento de compra superior al stock disponible (5 unidades) | Revertido en gas estimation (sin TX minada) |
| F-9 | Baneo del Jugador A (`banearJugador`) y bloqueo de compras | 0x4b56ccb5476cae2e91be6556bdcc77c0dd7b9e2fa8f712352ef0696da9bbcb57 |
| F-10 | Intento de ejecutar `crearItem` desde cuenta no propietaria | Revertido en gas estimation (`OwnableUnauthorizedAccount`) |