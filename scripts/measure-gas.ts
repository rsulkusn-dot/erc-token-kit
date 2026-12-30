// Расход газа развертывания и основных операций контрактов ProjectToken и AssetCertificate
// по квитанциям транзакций (gasUsed) в локальной сети Hardhat.
// Запуск: npx hardhat run scripts/measure-gas.ts
import { network } from "hardhat";
import { writeFileSync, mkdirSync } from "node:fs";

const { viem } = await network.create();
const publicClient = await viem.getPublicClient();
const [admin, alice, bob, carol, dave] = await viem.getWalletClients();

async function gasOf(hash: `0x${string}`): Promise<bigint> {
  const r = await publicClient.waitForTransactionReceipt({ hash });
  return r.gasUsed;
}

async function deployGas(name: string, args: unknown[]) {
  const { contract, deploymentTransaction } = await viem.sendDeploymentTransaction(
    name as any,
    args as any,
  );
  const gas = await gasOf(deploymentTransaction.hash);
  return { contract: contract as any, gas };
}

const SUPPLY = 1_000_000n * 10n ** 18n;
const results: Record<string, string> = {};

// ---------- ERC-20: ProjectToken ----------
const token = await deployGas("ProjectToken", [
  "Project Token", "PRJ", 10n * SUPPLY, SUPPLY, admin.account.address, 259200,
]);
const tokenAsAlice = await viem.getContractAt("ProjectToken" as any, token.contract.address, {
  client: { wallet: alice },
});
// Переводы и выпуск выполняются на адреса с нулевым балансом (запись нового слота
// хранилища), чтобы значения transfer, transferFrom и mint были сопоставимы.
results["ERC-20: развертывание"] = token.gas.toString();
results["ERC-20: transfer"] = (await gasOf(
  await token.contract.write.transfer([bob.account.address, 1000n]),
)).toString();
results["ERC-20: approve"] = (await gasOf(
  await token.contract.write.approve([alice.account.address, 5000n]),
)).toString();
results["ERC-20: transferFrom"] = (await gasOf(
  await (tokenAsAlice as any).write.transferFrom([admin.account.address, carol.account.address, 1000n]),
)).toString();
results["ERC-20: mint"] = (await gasOf(
  await token.contract.write.mint([dave.account.address, 1000n]),
)).toString();
results["ERC-20: burn"] = (await gasOf(
  await token.contract.write.burn([1000n]),
)).toString();

// ---------- ERC-721: AssetCertificate ----------
const nft = await deployGas("AssetCertificate", ["Asset Certificate", "ACERT", admin.account.address]);
const nftAsAlice = await viem.getContractAt("AssetCertificate" as any, nft.contract.address, {
  client: { wallet: alice },
});
results["ERC-721: развертывание"] = nft.gas.toString();
results["ERC-721: safeMint"] = (await gasOf(
  await nft.contract.write.safeMint([alice.account.address]),
)).toString();
results["ERC-721: transferFrom"] = (await gasOf(
  await (nftAsAlice as any).write.transferFrom([alice.account.address, bob.account.address, 0n]),
)).toString();

mkdirSync("reports", { recursive: true });
writeFileSync("reports/gas.json", JSON.stringify(results, null, 2));
console.log("Операция".padEnd(26), "Газ".padStart(10));
for (const [op, v] of Object.entries(results)) {
  console.log(op.padEnd(26), v.padStart(10));
}
