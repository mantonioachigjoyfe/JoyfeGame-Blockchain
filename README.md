# JoyfeGame — Proyecto Blockchain (Sepolia)

JoyfeGame es un sistema descentralizado desplegado en la red de pruebas Sepolia, donde existen tres contratos que gestionan: quién tiene permiso para entrar, la compra de nuestra moneda interna con ETH (JOY) y una tienda de objetos con límite de stock.

---

## 1. Qué hace cada contrato

El primer contrato que es el que gestiona básicamente la lista de acceso es `JoyfeWhitelist.sol` que identifica la dirección de cada wallet y la asocia con tres estados posibles ya sea Pendiente, Permitido y/o Baneado, además solo el administrador (`onlyOwner`) puede dar paso a usuarios nuevos con la función `autorizarJugador`. El contrato de `JoyfeToken.sol` se trata de la moneda propia del proyecto (JOY) y su función principal trata de gestionar la cantidad y las transferencias de los tokens. Y por último el contrato de la tienda que es `JoyfeGame.sol` que es el que une todo ya que se encarga de registrar a los jugadores que pasan la whitelist, también se encarga de vender los token a cambio de ETH y de la gestión de la tienda de objetos.

---

## 2. Cómo se comunican entre ellos

Para que los tres contratos logren trabajar juntos primero hay que desplegar `JoyfeWhitelist` y `JoyfeToken` para después desplegar `JoyfeGame` dandole las direcciones de las dos primeras en el constructor para guardarlas como referencias, luego desde la cuenta propietaria enlazamos los permisos ejecutando `setJoyfeGame` en la whitelist y `setMinter` en el token y de esa forma autorizamos a `JoyfeGame`. Una vez ya esté todo en marcha `JoyfeGame` consulta `estaPermitido()` en `JoyfeWhitelist` antes de que se registre o compre algo un jugador, llama a `mint()` en `JoyfeToken` para entregar los JOY cuando alguien ha pagado con ETH y utiliza `transferFrom()` en `JoyfeToken` para cobrar los objetos comprados en la tienda.

---

## 3. Cómo hemos resuelto la retirada automática

En cuanto a la retirada automática en lugar de dejar el ETH acumulado he resuelto la retirada de forma automática dentro de la propia función `comprarJoy()`, cuando un jugador compra tokens JOY se valida el pago y en la misma transaccion se reenvia directamente el `msg.value` recibido a la cartera del propietario (en este caso `owner()`) mediante `(bool enviado, ) = payable(owner()).call{value: msg.value}("")` y si `enviado` devuelve `false` revertimos toda la operacion con `FalloTransferenciaEth()` para de esa forma asegurar que nunca se entreguen tokens sin haberse completado el cobro.

---

## 4. Funcionalidad libre implementada

Por último como funcionalidad libre he implementado en la tienda de ítems un control de stock y un sistema de baneo, para empezar el propietario puede dar de alta artículos diferentes mediante `crearItem()` definiendo su precio y las unidades disponibles de ese nuevo Item. Los jugadores autorizados pueden adquirirlos con `comprarItem()`, el contrato verifica que haya disponible la cantidad que se haya pedido, descuenta esa cantidad del stock y actualiza el inventario del usuario. Por el otro lado existe `banearJugador()` que el administrador puede banear a cualquier jugador tanto en `JoyfeGame` como en `JoyfeWhitelist` impidiéndole volver a comprar tokens o ítems.