// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {ERC721} from "@openzeppelin/contracts@5.6.1/token/ERC721/ERC721.sol";
import {ERC721Burnable} from "@openzeppelin/contracts@5.6.1/token/ERC721/extensions/ERC721Burnable.sol";
import {ERC721Pausable} from "@openzeppelin/contracts@5.6.1/token/ERC721/extensions/ERC721Pausable.sol";
import {Ownable} from "@openzeppelin/contracts@5.6.1/access/Ownable.sol";
import {Ownable2Step} from "@openzeppelin/contracts@5.6.1/access/Ownable2Step.sol";
import {Base64} from "@openzeppelin/contracts@5.6.1/utils/Base64.sol";
import {Strings} from "@openzeppelin/contracts@5.6.1/utils/Strings.sol";

/// @title Коллекция ERC-721 «Сертификат актива»
/// @author Куснуяров Р. Э.
/// @notice Каждый токен подтверждает права на один учитываемый объект; выпуск
///         выполняет владелец контракта, предусмотрены сжигание и приостановка.
///         Описание и изображение токена формируются самим контрактом.
contract AssetCertificate is ERC721, ERC721Burnable, ERC721Pausable, Ownable2Step {
    uint256 private _nextTokenId;

    /// @notice Создает коллекцию и назначает владельца.
    /// @param name_ Название коллекции
    /// @param symbol_ Символ коллекции
    /// @param initialOwner Владелец контракта
    constructor(string memory name_, string memory symbol_, address initialOwner)
        ERC721(name_, symbol_)
        Ownable(initialOwner)
    {}

    /// @notice Безопасный выпуск: идентификатор увеличивается до обращения к получателю.
    /// @param to Получатель токена
    /// @return tokenId Идентификатор выпущенного токена
    function safeMint(address to) external onlyOwner returns (uint256 tokenId) {
        // Постфиксный инкремент нужен по смыслу: первый токен получает id 0.
        // solhint-disable-next-line gas-increment-by-one
        tokenId = _nextTokenId++;
        _safeMint(to, tokenId);
    }

    /// @notice Приостановка передач, выпуска и сжигания (только владелец).
    function pause() external onlyOwner {
        _pause();
    }

    /// @notice Снятие приостановки (только владелец).
    function unpause() external onlyOwner {
        _unpause();
    }

    /// @notice Метаданные токена в формате JSON с изображением SVG,
    ///         закодированные в Base64 (стандартное поле tokenURI ERC-721).
    /// @param tokenId Идентификатор существующего токена
    /// @return URI вида data:application/json;base64,...
    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        _requireOwned(tokenId);
        string memory id = Strings.toString(tokenId);
        // Функция чтения вызывается без транзакции (eth_call), расход газа не важен.
        // solhint-disable-next-line gas-small-strings
        string memory json = string.concat(
            "{\"name\":\"", name(), " #", id,
            unicode"\",\"description\":\"Сертификат актива № ", id,
            "\",\"image\":\"data:image/svg+xml;base64,",
            Base64.encode(bytes(_image(id))),
            "\"}"
        );
        return string.concat("data:application/json;base64,", Base64.encode(bytes(json)));
    }

    function _image(string memory id) private view returns (string memory) {
        // solhint-disable-next-line gas-small-strings
        return string.concat(
            "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 300 300\">",
            "<rect width=\"300\" height=\"300\" rx=\"24\" fill=\"#1f4e79\"/>",
            "<text x=\"150\" y=\"115\" font-family=\"Arial\" font-size=\"24\" ",
            "fill=\"#ffffff\" text-anchor=\"middle\">", name(), "</text>",
            "<text x=\"150\" y=\"195\" font-family=\"Arial\" font-size=\"64\" ",
            "fill=\"#ffffff\" text-anchor=\"middle\">#", id, "</text></svg>"
        );
    }

    function _update(address to, uint256 tokenId, address auth)
        internal
        override(ERC721, ERC721Pausable)
        returns (address)
    {
        return super._update(to, tokenId, auth);
    }
}
