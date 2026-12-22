// backend/tests/unit/infrastructure/database/connection.spec.ts
import { pool, testDatabaseConnection } from '../../../../src/infrastructure/database/connection';

describe('Database Connection Pool Configuration', () => {
  it('deve configurar o pool com capacidade expandida de no mínimo 35 conexões para escalabilidade na VPS', () => {
    const options = (pool as any).options;
    expect(options).toBeDefined();
    expect(options.max).toBe(35);
  });

  it('deve definir timeouts defensivos para liberar conexões ociosas e evitar bloqueios', () => {
    const options = (pool as any).options;
    expect(options.idleTimeoutMillis).toBe(30000);
    expect(options.connectionTimeoutMillis).toBe(5000);
  });
});

describe('testDatabaseConnection - Integridade das DDLs idempotentes', () => {
  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('deve executar todos os blocos DDL com parênteses balanceados e sintaxe CREATE TABLE fechada antes de ALTER TABLE', async () => {
    const executedSqls: string[] = [];
    const mockClient = {
      query: jest.fn(async (sql: string) => {
        executedSqls.push(sql);
        return { rows: [] };
      }),
      release: jest.fn(),
    };

    jest.spyOn(pool, 'connect').mockImplementation((async () => mockClient) as any);
    jest.spyOn(console, 'log').mockImplementation(() => {});
    const warnSpy = jest.spyOn(console, 'warn').mockImplementation(() => {});

    await testDatabaseConnection();

    expect(executedSqls.length).toBeGreaterThan(0);
    expect(mockClient.release).toHaveBeenCalledTimes(1);
    expect(warnSpy).not.toHaveBeenCalled();

    for (const sql of executedSqls) {
      // Remove literais entre aspas simples para não distorcer a contagem de parênteses
      const withoutStrings = sql.replace(/'(?:''|[^'])*'/g, "''");
      const openCount = (withoutStrings.match(/\(/g) || []).length;
      const closeCount = (withoutStrings.match(/\)/g) || []).length;
      expect(openCount).toBe(closeCount);

      // Valida cada instrução separadamente para impedir CREATE TABLE sem fechamento );
      const statements = withoutStrings
        .split(';')
        .map((s) => s.trim())
        .filter(Boolean);

      for (const stmt of statements) {
        const stmtOpen = (stmt.match(/\(/g) || []).length;
        const stmtClose = (stmt.match(/\)/g) || []).length;
        expect(stmtOpen).toBe(stmtClose);
        if (/^CREATE\s+TABLE\b/i.test(stmt)) {
          expect(stmt).not.toMatch(/\bALTER\s+TABLE\b/i);
        }
      }
    }
  });

  it('deve sincronizar todas as colunas PF/PJ e o backfill da migration 030 na tabela partners', async () => {
    const executedSqls: string[] = [];
    const mockClient = {
      query: jest.fn(async (sql: string) => {
        executedSqls.push(sql);
        return { rows: [] };
      }),
      release: jest.fn(),
    };

    jest.spyOn(pool, 'connect').mockImplementation((async () => mockClient) as any);
    jest.spyOn(console, 'log').mockImplementation(() => {});

    await testDatabaseConnection();

    const partnersBlock = executedSqls.find((sql) => /CREATE\s+TABLE\s+IF\s+NOT\s+EXISTS\s+partners\s*\(/i.test(sql));
    expect(partnersBlock).toBeDefined();

    // O CREATE TABLE partners deve fechar com ); antes de qualquer ALTER TABLE partners
    expect(partnersBlock).toMatch(
      /CREATE\s+TABLE\s+IF\s+NOT\s+EXISTS\s+partners\s*\([^;]*\);\s*ALTER\s+TABLE\s+partners/i
    );

    const allSql = executedSqls.join('\n');
    expect(allSql).toMatch(/ALTER\s+TABLE\s+partners\s+ADD\s+COLUMN\s+IF\s+NOT\s+EXISTS\s+legal_nature/i);
    expect(allSql).toMatch(/ALTER\s+TABLE\s+partners\s+ADD\s+COLUMN\s+IF\s+NOT\s+EXISTS\s+document_number/i);
    expect(allSql).toMatch(/ALTER\s+TABLE\s+partners\s+ADD\s+COLUMN\s+IF\s+NOT\s+EXISTS\s+document_type/i);
    expect(allSql).toMatch(/ALTER\s+TABLE\s+partners\s+ADD\s+COLUMN\s+IF\s+NOT\s+EXISTS\s+document_url/i);
    expect(allSql).toMatch(/ALTER\s+TABLE\s+partners\s+ADD\s+COLUMN\s+IF\s+NOT\s+EXISTS\s+company_name/i);
    expect(allSql).toMatch(/ALTER\s+TABLE\s+partners\s+ADD\s+COLUMN\s+IF\s+NOT\s+EXISTS\s+responsible_name/i);
    expect(allSql).toMatch(/UPDATE\s+partners\s+SET\s+document_number\s*=\s*cnpj/i);
  });

  it('deve liberar a conexão do pool mesmo se uma DDL falhar', async () => {
    const mockClient = {
      query: jest.fn().mockRejectedValueOnce(new Error('DDL falhou')).mockResolvedValue({ rows: [] }),
      release: jest.fn(),
    };

    jest.spyOn(pool, 'connect').mockImplementation((async () => mockClient) as any);
    jest.spyOn(console, 'log').mockImplementation(() => {});
    const warnSpy = jest.spyOn(console, 'warn').mockImplementation(() => {});

    await expect(testDatabaseConnection()).resolves.toBeUndefined();
    expect(warnSpy).toHaveBeenCalled();
    expect(mockClient.release).toHaveBeenCalledTimes(1);
  });
});
