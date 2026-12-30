import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";
import { readFileSync } from "node:fs";

// Параметры токена берутся из файла params/ProjectToken.json.
const params = JSON.parse(
  readFileSync(new URL("../../params/ProjectToken.json", import.meta.url), "utf8"),
);

// Идентификатор модуля Token20Module сохранен: под ним записано
// развертывание токена в Sepolia (ignition/deployments/chain-11155111).
export default buildModule("Token20Module", (m) => {
  // Администратор по умолчанию – первый аккаунт сети (аккаунт развертывания).
  const admin = m.getParameter("admin", m.getAccount(0));

  const token = m.contract("ProjectToken", [
    params.name,
    params.symbol,
    BigInt(params.cap),
    BigInt(params.initialSupply),
    admin,
    BigInt(params.adminDelaySeconds),
  ]);

  return { token };
});
