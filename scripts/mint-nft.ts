// Выпуск сертификатов AssetCertificate на адрес владельца контракта.
// Запуск: npx hardhat run scripts/mint-nft.ts --network sepolia
// Количество задается переменной окружения MINT_COUNT (по умолчанию 3).
// Адрес контракта берется из записи Ignition о развертывании в этой сети.
import { network } from "hardhat";
import { readFileSync } from "node:fs";

const { viem } = await network.create();
const publicClient = await viem.getPublicClient();
const [owner] = await viem.getWalletClients();
const chainId = await publicClient.getChainId();

const addresses = JSON.parse(
  readFileSync(`ignition/deployments/chain-${chainId}/deployed_addresses.json`, "utf8"),
);
const address = addresses["AssetCertificateModule#AssetCertificate"];
if (!address) throw new Error(`AssetCertificate не развернут в сети ${chainId}`);

const nft = await viem.getContractAt("AssetCertificate", address);
const count = Number(process.env.MINT_COUNT ?? "3");

console.log(`Сеть ${chainId}, контракт ${address}, получатель ${owner.account.address}`);
for (let i = 0; i < count; i++) {
  const hash = await nft.write.safeMint([owner.account.address]);
  const receipt = await publicClient.waitForTransactionReceipt({ hash });
  console.log(`safeMint: транзакция ${hash}, блок ${receipt.blockNumber}, статус ${receipt.status}`);
}
const balance = await nft.read.balanceOf([owner.account.address]);
console.log(`balanceOf(${owner.account.address}) = ${balance}`);
