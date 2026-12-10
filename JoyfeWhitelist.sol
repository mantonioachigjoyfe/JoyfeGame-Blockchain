// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract JoyfeWhitelist is Ownable {
    enum EstadoAcceso {
        Pendiente,
        Permitido,
        Baneado
    }

    address public joyfeGame;
    mapping(address => EstadoAcceso) private estados;

    event JoyfeGameActualizado(address indexed anterior, address indexed nuevo);
    event EstadoCuentaActualizado(address indexed cuenta, EstadoAcceso nuevoEstado);

    error SoloJoyfeGame(address llamante);
    error DireccionInvalida();

    constructor() Ownable(msg.sender) {}

    modifier soloJoyfeGame() {
        if (msg.sender != joyfeGame) {
            revert SoloJoyfeGame(msg.sender);
        }
        _;
    }

    function setJoyfeGame(address _joyfeGame) external onlyOwner {
        if (_joyfeGame == address(0)) revert DireccionInvalida();
        address anterior = joyfeGame;
        joyfeGame = _joyfeGame;
        emit JoyfeGameActualizado(anterior, _joyfeGame);
    }

    function allowAddress(address _cuenta) external soloJoyfeGame {
        if (_cuenta == address(0)) revert DireccionInvalida();
        estados[_cuenta] = EstadoAcceso.Permitido;
        emit EstadoCuentaActualizado(_cuenta, EstadoAcceso.Permitido);
    }

    function banAddress(address _cuenta) external soloJoyfeGame {
        if (_cuenta == address(0)) revert DireccionInvalida();
        estados[_cuenta] = EstadoAcceso.Baneado;
        emit EstadoCuentaActualizado(_cuenta, EstadoAcceso.Baneado);
    }

    function getEstado(address _cuenta) external view returns (EstadoAcceso) {
        return estados[_cuenta];
    }

    function isAllowed(address _cuenta) external view returns (bool) {
        return estados[_cuenta] == EstadoAcceso.Permitido;
    }

    function isBanned(address _cuenta) external view returns (bool) {
        return estados[_cuenta] == EstadoAcceso.Baneado;
    }
}