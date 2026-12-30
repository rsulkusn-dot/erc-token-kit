// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

// Копия contracts/ProjectToken.sol для Remix IDE: отличается только тем, что в путях
// импорта указана версия библиотеки (@5.6.1), чтобы Remix загрузил ту же версию.

import {ERC20} from "@openzeppelin/contracts@5.6.1/token/ERC20/ERC20.sol";
import {ERC20Burnable} from "@openzeppelin/contracts@5.6.1/token/ERC20/extensions/ERC20Burnable.sol";
import {ERC20Capped} from "@openzeppelin/contracts@5.6.1/token/ERC20/extensions/ERC20Capped.sol";
import {ERC20Pausable} from "@openzeppelin/contracts@5.6.1/token/ERC20/extensions/ERC20Pausable.sol";
import {AccessControlDefaultAdminRules} from
    "@openzeppelin/contracts@5.6.1/access/extensions/AccessControlDefaultAdminRules.sol";

/// @title Токен ERC-20, созданный по методике
/// @author Куснуяров Р. Э.
/// @notice Выпуск по роли MINTER_ROLE, приостановка по роли PAUSER_ROLE,
///         сжигание, предельное предложение, двухшаговая передача администратора.
contract ProjectToken is
    ERC20,
    ERC20Burnable,
    ERC20Capped,
    ERC20Pausable,
    AccessControlDefaultAdminRules
{
    /// @notice Роль, разрешающая выпуск новых токенов.
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    /// @notice Роль, разрешающая приостановку и возобновление операций.
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");

    /// @notice Создает токен, назначает роли и зачисляет начальный выпуск администратору.
    /// @param name_ Название токена
    /// @param symbol_ Символ токена
    /// @param cap_ Предельное предложение (в минимальных единицах)
    /// @param initialSupply Начальный выпуск, зачисляемый администратору
    /// @param admin Администратор, держатель ролей MINTER_ROLE и PAUSER_ROLE
    /// @param adminDelay Задержка (с) при передаче роли администратора
    constructor(
        string memory name_,
        string memory symbol_,
        uint256 cap_,
        uint256 initialSupply,
        address admin,
        uint48 adminDelay
    )
        ERC20(name_, symbol_)
        ERC20Capped(cap_)
        AccessControlDefaultAdminRules(adminDelay, admin)
    {
        _grantRole(MINTER_ROLE, admin);
        _grantRole(PAUSER_ROLE, admin);
        _mint(admin, initialSupply);
    }

    /// @notice Выпуск новых токенов; доступен только держателю MINTER_ROLE.
    /// @param to Получатель выпущенных токенов
    /// @param amount Количество токенов (в минимальных единицах)
    function mint(address to, uint256 amount) external onlyRole(MINTER_ROLE) {
        _mint(to, amount);
    }

    /// @notice Приостановка переводов, выпуска и сжигания.
    function pause() external onlyRole(PAUSER_ROLE) {
        _pause();
    }

    /// @notice Снятие приостановки.
    function unpause() external onlyRole(PAUSER_ROLE) {
        _unpause();
    }

    /// @dev Единая точка изменения балансов: проверки cap и паузы
    ///      применяются к переводу, выпуску и сжиганию одинаково.
    function _update(address from, address to, uint256 value)
        internal
        override(ERC20, ERC20Capped, ERC20Pausable)
    {
        super._update(from, to, value);
    }
}
