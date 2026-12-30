import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";
import { readFileSync } from "node:fs";

// Параметры коллекции берутся из файла params/AssetCertificate.json.
const params = JSON.parse(
  readFileSync(new URL("../../params/AssetCertificate.json", import.meta.url), "utf8"),
);

export default buildModule("AssetCertificateModule", (m) => {
  // Владелец по умолчанию – первый аккаунт сети (аккаунт развертывания).
  const owner = m.getParameter("owner", m.getAccount(0));

  const nft = m.contract("AssetCertificate", [params.name, params.symbol, owner]);

  return { nft };
});
