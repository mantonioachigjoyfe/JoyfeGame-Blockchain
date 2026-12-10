// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract JoyfeToken is ERC20, Ownable {
    address public minter;

    event MinterActualizado(address indexed antiguoMinter, address indexed nuevoMinter);

    error NoAutorizadoParaMintear(address llamante);
    error DireccionInvalida();

    constructor() ERC20("JoyfeToken", "JOY") Ownable(msg.sender) {}

    modifier soloMinter() {
        if (msg.sender != minter) {
            revert NoAutorizadoParaMintear(msg.sender);
        }
        _;
    }

    function setMinter(address _nuevoMinter) external onlyOwner {
        if (_nuevoMinter == address(0)) revert DireccionInvalida();
        address anterior = minter;
        minter = _nuevoMinter;
        emit MinterActualizado(anterior, _nuevoMinter);
    }

    function mint(address _to, uint256 _amount) external soloMinter {
        _mint(_to, _amount);
    }
}