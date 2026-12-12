// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

interface IJoyfeToken {
    function mint(address _to, uint256 _amount) external;
    function transferFrom(address _from, address _to, uint256 _amount) external returns (bool);
}

interface IJoyfeWhitelist {
    function allowAddress(address _cuenta) external;
    function banAddress(address _cuenta) external;
    function isAllowed(address _cuenta) external view returns (bool);
    function isBanned(address _cuenta) external view returns (bool);
}

contract JoyfeGame is Ownable {
    struct Jugador {
        string aliasJugador;
        uint256 fechaAlta;
        uint256 itemsComprados;
        bool registrado;
    }

    struct Item {
        uint256 id;
        string nombre;
        uint256 precioJoy;
        uint256 stock;
        bool activo;
    }

    IJoyfeToken public immutable joyfeToken;
    IJoyfeWhitelist public immutable joyfeWhitelist;

    uint256 public precioJoyEnWei;
    uint256 public totalJugadores;
    uint256 public totalItems;

    mapping(address => Jugador) public jugadores;
    mapping(uint256 => Item) public catalogo;
    mapping(address => mapping(uint256 => uint256)) public inventarioJugador;

    event JugadorRegistrado(address indexed cuenta, string aliasJugador, uint256 fecha);
    event JugadorBaneado(address indexed cuenta);
    event TokensComprados(address indexed comprador, uint256 weiPagados, uint256 tokensJoyRecibidos);
    event ItemCreado(uint256 indexed id, string nombre, uint256 precioJoy, uint256 stock);
    event ItemComprado(address indexed comprador, uint256 indexed idItem, uint256 cantidad, uint256 costeTotalJoy);
    event PrecioJoyActualizado(uint256 nuevoPrecioWei);

    error NoEnWhitelist(address cuenta);
    error JugadorYaRegistrado(address cuenta);
    error AliasVacio();
    error CantidadEthCero();
    error ItemInexistenteOInactivo(uint256 idItem);
    error StockInsuficiente(uint256 idItem, uint256 disponible);
    error FalloTransferenciaEth();
    error FalloTransferenciaJoy();

    constructor(
        address _tokenAddress,
        address _whitelistAddress,
        uint256 _precioInicialJoyWei
    ) Ownable(msg.sender) {
        joyfeToken = IJoyfeToken(_tokenAddress);
        joyfeWhitelist = IJoyfeWhitelist(_whitelistAddress);
        precioJoyEnWei = _precioInicialJoyWei;
    }

    modifier soloWhitelist() {
        if (!joyfeWhitelist.isAllowed(msg.sender)) {
            revert NoEnWhitelist(msg.sender);
        }
        _;
    }

    function autorizarJugador(address _cuenta) external onlyOwner {
        joyfeWhitelist.allowAddress(_cuenta);
    }

    function banearJugador(address _cuenta) external onlyOwner {
        joyfeWhitelist.banAddress(_cuenta);
        emit JugadorBaneado(_cuenta);
    }

    function registrarJugador(string calldata _alias) external soloWhitelist {
        if (bytes(_alias).length == 0) revert AliasVacio();
        if (jugadores[msg.sender].registrado) revert JugadorYaRegistrado(msg.sender);

        jugadores[msg.sender] = Jugador({
            aliasJugador: _alias,
            fechaAlta: block.timestamp,
            itemsComprados: 0,
            registrado: true
        });
        totalJugadores++;

        emit JugadorRegistrado(msg.sender, _alias, block.timestamp);
    }

    function comprarJoy() external payable soloWhitelist {
        if (msg.value == 0) revert CantidadEthCero();

        uint256 cantidadJoy = (msg.value * 10 ** 18) / precioJoyEnWei;
        require(cantidadJoy > 0, "ETH insuficiente para 1 wei de JOY");

        (bool enviado, ) = payable(owner()).call{value: msg.value}("");
        if (!enviado) revert FalloTransferenciaEth();

        joyfeToken.mint(msg.sender, cantidadJoy);

        emit TokensComprados(msg.sender, msg.value, cantidadJoy);
    }

    function crearItem(
        string calldata _nombre,
        uint256 _precioJoy,
        uint256 _stock
    ) external onlyOwner {
        totalItems++;
        catalogo[totalItems] = Item({
            id: totalItems,
            nombre: _nombre,
            precioJoy: _precioJoy,
            stock: _stock,
            activo: true
        });

        emit ItemCreado(totalItems, _nombre, _precioJoy, _stock);
    }

    function comprarItem(uint256 _idItem, uint256 _cantidad) external soloWhitelist {
        Item storage item = catalogo[_idItem];
        if (!item.activo || item.id == 0) revert ItemInexistenteOInactivo(_idItem);
        if (_cantidad == 0 || item.stock < _cantidad) revert StockInsuficiente(_idItem, item.stock);

        uint256 costeTotal = item.precioJoy * _cantidad;
        item.stock -= _cantidad;

        if (jugadores[msg.sender].registrado) {
            jugadores[msg.sender].itemsComprados += _cantidad;
        }
        inventarioJugador[msg.sender][_idItem] += _cantidad;

        bool pagado = joyfeToken.transferFrom(msg.sender, owner(), costeTotal);
        if (!pagado) revert FalloTransferenciaJoy();

        emit ItemComprado(msg.sender, _idItem, _cantidad, costeTotal);
    }

    function actualizarPrecioJoy(uint256 _nuevoPrecioWei) external onlyOwner {
        require(_nuevoPrecioWei > 0, "El precio debe ser mayor que 0");
        precioJoyEnWei = _nuevoPrecioWei;
        emit PrecioJoyActualizado(_nuevoPrecioWei);
    }
}