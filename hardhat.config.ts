import type { HardhatUserConfig } from "hardhat/config";
import { configVariable } from "hardhat/config";
import hardhatToolboxViemPlugin from "@nomicfoundation/hardhat-toolbox-viem";

// Версии компилятора и EVM заданы явно: значение evmVersion по умолчанию
// меняется от релиза к релизу solc, что изменило бы байт-код при обновлении.
const config: HardhatUserConfig = {
  plugins: [hardhatToolboxViemPlugin],
  solidity: {
    profiles: {
      default: {
        version: "0.8.30",
        settings: {
          evmVersion: "prague",
          optimizer: { enabled: true, runs: 200 },
        },
      },
    },
  },
  networks: {
    // Локальный узел, запускаемый командой npx hardhat node.
    localhost: {
      type: "http",
      chainType: "l1",
      url: "http://127.0.0.1:8545",
    },
    // Тестовая сеть Sepolia: адрес узла и ключ берутся из хранилища keystore
    // Hardhat и не записываются в файлы проекта.
    sepolia: {
      type: "http",
      chainType: "l1",
      url: configVariable("SEPOLIA_RPC_URL"),
      accounts: [configVariable("SEPOLIA_PRIVATE_KEY")],
    },
  },
  verify: {
    etherscan: {
      apiKey: configVariable("ETHERSCAN_API_KEY"),
    },
  },
};

export default config;
