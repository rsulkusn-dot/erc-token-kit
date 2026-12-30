# erc-token-kit

Практическая часть ВКР «Разработка методики создания смарт-контрактов стандартов ERC-20 и ERC-721 на платформе Ethereum». Проект показывает применение методики (глава 2 ВКР) к двум контрактам: токену ProjectToken (ERC-20, символ PRJ) и коллекции AssetCertificate (ERC-721, символ ACERT, сертификаты учитываемых активов с метаданными, которые формирует сам контракт).

Результаты, приведенные в главе 3 ВКР, получены 04–05.12.2026 на Windows 11; сборка, статический анализ и измерение газа повторены 17.12.2026 после исключения из проекта вспомогательных контрактов сравнения газа. Протоколы хранятся в `reports/`, журнал функциональных проверок и снимки экрана приведены в приложениях Б и Г ВКР.

## Состав

| Каталог / файл | Содержимое | Этап методики |
|---|---|---|
| `params/ProjectToken.json`, `params/AssetCertificate.json` | Параметры токенов: стандарт, название, символ, выпуск | 1 |
| `contracts/ProjectToken.sol` | ERC-20: Burnable, Capped, Pausable, роли с задержкой передачи администратора | 4 |
| `contracts/AssetCertificate.sol` | ERC-721: безопасный выпуск, Burnable, Pausable, Ownable2Step, tokenURI с JSON и SVG в контракте | 4 |
| `hardhat.config.ts`, `package.json`, `package-lock.json` | solc 0.8.30, EVM prague, оптимизатор 200; точные версии пакетов; сети `localhost`, `sepolia` | 3 |
| `.solhint.json`, `scripts/run_analysis.py` | Solhint, Slither, slither-check-erc | 5 |
| `remix/*.sol`, `remix/*.flat.sol` | Копии контрактов для Remix IDE (импорт `@openzeppelin/contracts@5.6.1`) и «плоские» версии | 6, 7 |
| `remix/AssetCertificate.sepolia-standard-input.json` | Стандартный JSON-вход компилятора для AssetCertificate, развернутого из Remix; дает байт-код, совпадающий с кодом в сети | 7 |
| `ignition/modules/` | Модули развертывания Hardhat Ignition (значения берутся из `params/`) | 7 |
| `scripts/mint-nft.ts`, `scripts/sepolia.cmd` | Выпуск сертификатов и вспомогательные команды для сети Sepolia | 7 |
| `scripts/measure-gas.ts` | Расход газа развертывания и основных операций обоих контрактов по квитанциям транзакций | оценка |
| `reports/` | Протоколы сборки, анализа, газа и развертывания | 5–7 |

В проекте два смарт-контракта: ProjectToken (ERC-20) и AssetCertificate (ERC-721). Они проверяются статическим анализом (этап 5) и функциональным тестированием в Remix IDE (проверки П1–П22) и в тестовой сети Sepolia с кошельком MetaMask (проверки М1–М5).

## Требования

- Node.js 26.14.0 (в работе использовалась переносимая сборка `..\_tools_bin\node-v26.14.0-win-x64`; подойдет и установленная).
- Python 3.13 с пакетами `slither-analyzer==0.11.6` и `solc-select` (в работе – окружение `..\.venv`).
- Браузер с доступом к Remix IDE (в работе – Remix IDE 2.6.18 и 2.6.19) и расширением MetaMask.

Версии npm-пакетов зафиксированы точно в `package.json` и `package-lock.json`: Hardhat 3.24.0, hardhat-toolbox-viem 5.0.7, OpenZeppelin Contracts 5.6.1, Solhint 6.2.5.

## Сборка и статическая проверка (этапы 3–5)

```powershell
$env:Path = "..\_tools_bin\node-v26.14.0-win-x64;..\.venv\Scripts;" + $env:Path   # если Node.js и Slither не установлены глобально
Set-Alias npx npx.cmd; Set-Alias npm npm.cmd   # если PowerShell запрещает сценарии .ps1
npm ci                                   # только при первом запуске
npx hardhat build                        # Compiled 2 Solidity files with solc 0.8.30 (evm target: prague)
npx solhint "contracts/**/*.sol"         # 0 замечаний
$env:SOLC_VERSION = "0.8.30"             # Slither должен использовать тот же компилятор
python scripts/run_analysis.py           # Slither: 0 замечаний; slither-check-erc → reports/analysis/
npx hardhat run scripts/measure-gas.ts   # reports/gas.json
```

`run_analysis.py` считает отсутствие отчета Slither ошибкой: если выбран другой компилятор, анализ завершается сообщением, а не пустым результатом.

## Функциональное тестирование (этап 6)

1. В Remix IDE создать рабочую область и загрузить `remix/ProjectToken.sol` и `remix/AssetCertificate.sol` (при недоступности импорта – `*.flat.sol`).
2. Компилятор 0.8.30, EVM prague, оптимизатор 200; окружение Remix VM (Prague).
3. От первого аккаунта A1 развернуть `ProjectToken("Project Token", "PRJ", 10000000000000000000000000, 1000000000000000000000000, <A1>, 259200)` и `AssetCertificate("Asset Certificate", "ACERT", <A1>)`.
4. Выполнить проверки П1–П22 по таблицам 3.3, 3.4 и Б.1 ВКР. Результаты приведены в тех же таблицах.

## Развертывание в локальной сети (этап 7)

В двух окнах терминала:

```powershell
npx hardhat node
```

```powershell
npx hardhat ignition deploy ignition/modules/ProjectToken.ts --network localhost
npx hardhat ignition deploy ignition/modules/AssetCertificate.ts --network localhost
```

Запись о развертывании хранится в `ignition/deployments/chain-31337` (ProjectToken – `0x5FbDB2315678afecb367f032d93F642f64180aa3`, AssetCertificate – `0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512`), протокол – `reports/deploy_local.txt`. Чтобы развернуть заново, каталог `chain-31337` нужно переименовать.

## Развертывание в Sepolia (выполняет владелец ключей)

Выполнено 05.12.2026 с аккаунта `0x414fA67e69A30D4F99e17E9B327f9E73d8D08D13` (таблица 3.5 ВКР):

| Контракт | Адрес в Sepolia | Способ | Исходный код |
|---|---|---|---|
| ProjectToken | [`0x78d97B8D6e4aee31a462D0bC9Aa223A4f6C31E81`](https://sepolia.etherscan.io/address/0x78d97B8D6e4aee31a462D0bC9Aa223A4f6C31E81#code) | Hardhat Ignition, `reports/deploy_sepolia_token.txt` | Верифицирован: Etherscan, Blockscout, Sourcify |
| AssetCertificate | [`0xc8a7CEdDDd449f4e09bBAaa8b60721930Fa0B558`](https://sepolia.etherscan.io/address/0xc8a7CEdDDd449f4e09bBAaa8b60721930Fa0B558) | Remix IDE 2.6.19 + MetaMask, `reports/deploy_sepolia_assetcertificate.txt` | В обозревателях не опубликован; байт-код совпадает с компиляцией `remix/AssetCertificate.sepolia-standard-input.json` |

На адрес владельца выпущены сертификаты 0–3; 100 PRJ и сертификат № 2 переведены на второй аккаунт `0x8779a1fc2c0b64333fe7c19e5a7ecd72c260ead5` (проверки М1–М5, таблица 3.6 ВКР).

Расход газа на развертывание в Sepolia (10 166 789 и 10 135 489) в 6,6–6,9 раза больше, чем в локальной сети: в Sepolia действует обновление Glamsterdam с EIP-8037 (размещение байта кода – 1530 газа вместо 200).

### Вариант 1: Hardhat Ignition

Секреты не хранятся в файлах проекта; они задаются в зашифрованном хранилище Hardhat (или командой `scripts\sepolia.cmd set NAME`):

```powershell
npx hardhat keystore set SEPOLIA_RPC_URL
npx hardhat keystore set SEPOLIA_PRIVATE_KEY
npx hardhat keystore set ETHERSCAN_API_KEY
```

```powershell
npx hardhat ignition deploy ignition/modules/ProjectToken.ts --network sepolia --verify
npx hardhat ignition deploy ignition/modules/AssetCertificate.ts --network sepolia --verify
npx hardhat run scripts/mint-nft.ts --network sepolia
```

Используйте отдельный аккаунт только с тестовым эфиром. Администратора и владельца можно задать файлом параметров Ignition (`--parameters params.json`, например `{"Token20Module": {"admin": "0x..."}, "AssetCertificateModule": {"owner": "0x..."}}`). Если PowerShell запрещает сценарии `.ps1`, те же действия выполняет `scripts\sepolia.cmd` (`list`, `set`, `deploy-token`, `deploy-nft`, `mint-nft [N]`, `verify`, `status`).

### Вариант 2: Remix IDE и MetaMask (так развернут AssetCertificate)

1. В Remix открыть `remix/AssetCertificate.sol`, компилятор 0.8.30, EVM prague, оптимизатор 200.
2. Deploy & Run → Environment: Browser Extension → MetaMask; в MetaMask выбрать сеть Sepolia.
3. Развернуть `AssetCertificate("Asset Certificate", "ACERT", <адрес владельца>)` и подтвердить транзакцию в MetaMask.
4. Remix 2.6.19 может вывести `creation of AssetCertificate errored: ... indexOf is not a function` при успешной транзакции. Проверить статус транзакции в обозревателе блоков и подключить контракт кнопкой Deployed Contracts → «+ Add Contract» по адресу.
5. Выпустить сертификаты функцией `safeMint(<адрес>)`, каждую транзакцию подтвердить в MetaMask.
6. Опубликовать исходный код (по желанию): Etherscan → Verify and Publish → Solidity (Standard-Json-Input), компилятор v0.8.30+commit.73712a01, файл `remix/AssetCertificate.sepolia-standard-input.json`, параметры конструктора – ABI-кодированные значения из транзакции развертывания.

Кошелек MetaMask с режимом смарт-аккаунта (EIP-7702) отправляет вызовы функций контрактов через контракт-посредник DelegationManager; отправителем для контракта остается аккаунт владельца.

### Добавление токенов в MetaMask

- ERC-20: вкладка «Токены», импорт пользовательского токена по адресу `0x78d97B8D6e4aee31a462D0bC9Aa223A4f6C31E81` (символ PRJ и 18 знаков подставляются автоматически).
- NFT: вкладка «NFT», импорт NFT по адресу `0xc8a7CEdDDd449f4e09bBAaa8b60721930Fa0B558` и ID токена (0, 1, 2, 3).

Адрес, хеш транзакции и ссылку на код следует внести в таблицу В.2 ВКР; процедура описана в приложении Д ВКР.
