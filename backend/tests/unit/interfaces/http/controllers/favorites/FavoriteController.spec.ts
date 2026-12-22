// backend/tests/unit/interfaces/http/controllers/favorites/FavoriteController.spec.ts
import { Request, Response } from 'express';
import { FavoriteController } from '../../../../../../src/interfaces/http/controllers/favorites/FavoriteController';
import { Result } from '../../../../../../src/domain/Result';

describe('FavoriteController', () => {
  let controller: FavoriteController;
  let addMock: { execute: jest.Mock };
  let removeMock: { execute: jest.Mock };
  let listMock: { execute: jest.Mock };
  let statusMock: jest.Mock;
  let jsonMock: jest.Mock;
  let res: Partial<Response>;

  beforeEach(() => {
    addMock = { execute: jest.fn() };
    removeMock = { execute: jest.fn() };
    listMock = { execute: jest.fn() };

    controller = new FavoriteController(addMock as any, removeMock as any, listMock as any);

    jsonMock = jest.fn();
    statusMock = jest.fn().mockReturnValue({ json: jsonMock });
    res = { status: statusMock, json: jsonMock };

    jest.spyOn(console, 'error').mockImplementation(() => {});
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  const authReq = {
    user: { id: 'user-1', role: 'CELIACO' },
    params: { targetId: 'partner-1' },
    body: { partnerId: 'partner-1' },
  } as unknown as Request;

  const unauthReq = {
    params: { targetId: 'partner-1' },
    body: { partnerId: 'partner-1' },
  } as unknown as Request;

  it('deve cobrir 401, 201, 400 e 500 para add', async () => {
    await controller.add(unauthReq, res as Response);
    expect(statusMock).toHaveBeenCalledWith(401);

    statusMock.mockClear();
    addMock.execute.mockResolvedValueOnce(
      Result.ok({ id: 'f-1', userId: 'user-1', partnerId: 'partner-1', createdAt: new Date() })
    );
    await controller.add(authReq, res as Response);
    expect(statusMock).toHaveBeenCalledWith(201);

    statusMock.mockClear();
    addMock.execute.mockResolvedValueOnce(Result.fail('Alvo inválido'));
    await controller.add(authReq, res as Response);
    expect(statusMock).toHaveBeenCalledWith(400);

    statusMock.mockClear();
    addMock.execute.mockRejectedValueOnce(new Error('DB offline'));
    await expect(controller.add(authReq, res as Response)).resolves.toBeUndefined();
    expect(statusMock).toHaveBeenCalledWith(500);
    expect(jsonMock).toHaveBeenCalledWith({ error: expect.any(String) });
  });

  it('deve cobrir 401, 200, 400 e 500 para remove', async () => {
    await controller.remove(unauthReq, res as Response);
    expect(statusMock).toHaveBeenCalledWith(401);

    statusMock.mockClear();
    removeMock.execute.mockResolvedValueOnce(Result.ok(undefined));
    await controller.remove(authReq, res as Response);
    expect(statusMock).toHaveBeenCalledWith(200);

    statusMock.mockClear();
    removeMock.execute.mockResolvedValueOnce(Result.fail('Favorito não encontrado'));
    await controller.remove(authReq, res as Response);
    expect(statusMock).toHaveBeenCalledWith(400);

    statusMock.mockClear();
    removeMock.execute.mockRejectedValueOnce(new Error('DB offline'));
    await expect(controller.remove(authReq, res as Response)).resolves.toBeUndefined();
    expect(statusMock).toHaveBeenCalledWith(500);
    expect(jsonMock).toHaveBeenCalledWith({ error: expect.any(String) });
  });

  it('deve cobrir 401, 200, 400 e 500 para list', async () => {
    await controller.list(unauthReq, res as Response);
    expect(statusMock).toHaveBeenCalledWith(401);

    statusMock.mockClear();
    listMock.execute.mockResolvedValueOnce(Result.ok([]));
    await controller.list(authReq, res as Response);
    expect(statusMock).toHaveBeenCalledWith(200);

    statusMock.mockClear();
    listMock.execute.mockResolvedValueOnce(Result.fail('Erro ao buscar'));
    await controller.list(authReq, res as Response);
    expect(statusMock).toHaveBeenCalledWith(400);

    statusMock.mockClear();
    listMock.execute.mockRejectedValueOnce(new Error('DB offline'));
    await expect(controller.list(authReq, res as Response)).resolves.toBeUndefined();
    expect(statusMock).toHaveBeenCalledWith(500);
    expect(jsonMock).toHaveBeenCalledWith({ error: expect.any(String) });
  });
});
