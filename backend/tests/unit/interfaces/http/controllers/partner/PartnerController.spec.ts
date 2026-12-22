// backend/tests/unit/interfaces/http/controllers/partner/PartnerController.spec.ts
import { Request, Response } from 'express';
import { PartnerController } from '../../../../../../src/interfaces/http/controllers/partner/PartnerController';
import { Result } from '../../../../../../src/domain/Result';

describe('PartnerController', () => {
  let controller: PartnerController;
  let mocks: {
    register: { execute: jest.Mock };
    getPartner: { execute: jest.Mock };
    approve: { execute: jest.Mock };
    submitForReview: { execute: jest.Mock };
    update: { execute: jest.Mock };
    reject: { execute: jest.Mock };
    suspend: { execute: jest.Mock };
    reactivate: { execute: jest.Mock };
    updateOperationalStatus: { execute: jest.Mock };
    listUserPartners: { execute: jest.Mock };
    listAdminPartners: { execute: jest.Mock };
    listPublicPartners: { execute: jest.Mock };
  };
  let statusMock: jest.Mock;
  let jsonMock: jest.Mock;
  let res: Partial<Response>;

  beforeEach(() => {
    mocks = {
      register: { execute: jest.fn() },
      getPartner: { execute: jest.fn() },
      approve: { execute: jest.fn() },
      submitForReview: { execute: jest.fn() },
      update: { execute: jest.fn() },
      reject: { execute: jest.fn() },
      suspend: { execute: jest.fn() },
      reactivate: { execute: jest.fn() },
      updateOperationalStatus: { execute: jest.fn() },
      listUserPartners: { execute: jest.fn() },
      listAdminPartners: { execute: jest.fn() },
      listPublicPartners: { execute: jest.fn() },
    };

    controller = new PartnerController(
      mocks.register as any,
      mocks.getPartner as any,
      mocks.approve as any,
      mocks.submitForReview as any,
      mocks.update as any,
      mocks.reject as any,
      mocks.suspend as any,
      mocks.reactivate as any,
      mocks.updateOperationalStatus as any,
      mocks.listUserPartners as any,
      mocks.listAdminPartners as any,
      mocks.listPublicPartners as any
    );

    jsonMock = jest.fn();
    statusMock = jest.fn().mockReturnValue({ json: jsonMock });
    res = { status: statusMock, json: jsonMock };

    jest.spyOn(console, 'error').mockImplementation(() => {});
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  const authReq = {
    user: { id: 'user-1', role: 'ADMIN' },
    params: { id: 'partner-1' },
    body: { name: 'Loja', status: 'ACTIVE', reason: 'Motivo', isDraft: false },
  } as unknown as Request;

  const unauthReq = {
    params: { id: 'partner-1' },
    body: { name: 'Loja', status: 'ACTIVE', reason: 'Motivo' },
  } as unknown as Request;

  describe('register', () => {
    it('deve retornar 201 ao cadastrar estabelecimento com sucesso', async () => {
      const dto = { id: 'p-1', name: 'Loja' };
      mocks.register.execute.mockResolvedValue(Result.ok(dto));

      await controller.register(authReq, res as Response);

      expect(statusMock).toHaveBeenCalledWith(201);
      expect(jsonMock).toHaveBeenCalledWith(dto);
    });

    it('deve retornar 401 sem usuário autenticado', async () => {
      await controller.register(unauthReq, res as Response);
      expect(statusMock).toHaveBeenCalledWith(401);
    });

    it('deve retornar 400 quando o caso de uso falhar', async () => {
      mocks.register.execute.mockResolvedValue(Result.fail('Dados inválidos'));
      await controller.register(authReq, res as Response);
      expect(statusMock).toHaveBeenCalledWith(400);
    });

    it('deve retornar 400 em conflito 23505 de documento fiscal e 500 em erro genérico', async () => {
      mocks.register.execute.mockRejectedValueOnce({ code: '23505', constraint: 'partners_cnpj_key' });
      await controller.register(authReq, res as Response);
      expect(statusMock).toHaveBeenCalledWith(400);

      statusMock.mockClear();
      mocks.register.execute.mockRejectedValueOnce(new Error('DB crash'));
      await controller.register(authReq, res as Response);
      expect(statusMock).toHaveBeenCalledWith(500);
    });
  });

  describe('listPublicPartners', () => {
    it('deve retornar 200 com a lista de parceiros públicos', async () => {
      const partners = [{ id: 'p-1', name: 'Padaria Segura' }];
      mocks.listPublicPartners.execute.mockResolvedValue(Result.ok(partners));

      await controller.listPublicPartners({} as Request, res as Response);

      expect(statusMock).toHaveBeenCalledWith(200);
      expect(jsonMock).toHaveBeenCalledWith(partners);
    });

    it('deve retornar 400 quando o caso de uso falhar', async () => {
      mocks.listPublicPartners.execute.mockResolvedValue(Result.fail('Falha de validação'));

      await controller.listPublicPartners({} as Request, res as Response);

      expect(statusMock).toHaveBeenCalledWith(400);
    });

    it('deve capturar exceções inesperadas do banco e responder 500 sem rejeitar a promise', async () => {
      mocks.listPublicPartners.execute.mockRejectedValue(
        new Error('column "legal_nature" does not exist')
      );

      await expect(
        controller.listPublicPartners({} as Request, res as Response)
      ).resolves.toBeUndefined();

      expect(statusMock).toHaveBeenCalledWith(500);
      expect(jsonMock).toHaveBeenCalledWith({
        error: expect.any(String),
      });
    });
  });

  describe('getPartner', () => {
    it('deve retornar 200 quando encontrado e 404 quando falhar', async () => {
      mocks.getPartner.execute.mockResolvedValueOnce(Result.ok({ id: 'partner-1' }));
      await controller.getPartner(authReq, res as Response);
      expect(statusMock).toHaveBeenCalledWith(200);

      statusMock.mockClear();
      mocks.getPartner.execute.mockResolvedValueOnce(Result.fail('Parceiro não encontrado'));
      await controller.getPartner(unauthReq, res as Response);
      expect(statusMock).toHaveBeenCalledWith(404);
    });
  });

  describe('fluxos autenticados (sucesso, 401, 400 e 500 defensivo)', () => {
    const authMethods = [
      ['update', 'update'],
      ['submitForReview', 'submitForReview'],
      ['updateOperationalStatus', 'updateOperationalStatus'],
      ['approve', 'approve'],
      ['reject', 'reject'],
      ['suspend', 'suspend'],
      ['reactivate', 'reactivate'],
      ['listUserPartners', 'listUserPartners'],
      ['listAdminPartners', 'listAdminPartners'],
    ] as const;

    it.each(authMethods)(
      'deve cobrir 401, 200 e 400 para %s',
      async (methodName, mockKey) => {
        await (controller as any)[methodName](unauthReq, res as Response);
        expect(statusMock).toHaveBeenCalledWith(401);

        statusMock.mockClear();
        mocks[mockKey].execute.mockResolvedValueOnce(Result.ok([]));
        await (controller as any)[methodName](authReq, res as Response);
        expect(statusMock).toHaveBeenCalledWith(200);

        statusMock.mockClear();
        mocks[mockKey].execute.mockResolvedValueOnce(Result.fail('Erro de negócio'));
        await (controller as any)[methodName](authReq, res as Response);
        expect(statusMock).toHaveBeenCalledWith(400);
      }
    );

    it.each([
      ['getPartner', 'getPartner'],
      ...authMethods,
    ] as const)(
      'deve responder 500 sem rejeitar a promise quando %s lançar erro inesperado',
      async (methodName, mockKey) => {
        mocks[mockKey].execute.mockRejectedValue(new Error('Falha inesperada no banco'));

        await expect(
          (controller as any)[methodName](authReq, res as Response)
        ).resolves.toBeUndefined();

        expect(statusMock).toHaveBeenCalledWith(500);
        expect(jsonMock).toHaveBeenCalledWith({
          error: expect.any(String),
        });
      }
    );

    it('deve retornar 400 quando update violar unicidade de documento fiscal (código 23505)', async () => {
      mocks.update.execute.mockRejectedValue({
        code: '23505',
        constraint: 'partners_document_number_key',
      });

      await expect(controller.update(authReq, res as Response)).resolves.toBeUndefined();

      expect(statusMock).toHaveBeenCalledWith(400);
      expect(jsonMock).toHaveBeenCalledWith({
        error: 'Já existe um estabelecimento cadastrado com este documento fiscal.',
      });
    });
  });
});
