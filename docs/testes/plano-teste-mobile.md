# Plano de Teste Manual: App Mobile CeLiLac

Roteiro para testar o que está implementado em `frontend/mobile-app`, contra a API remota.

## Como me dar feedback

Informe o ID do caso e o resultado. Exemplos:

- `AUT-03 ok`
- `BUS-05 falhou: o "Carregar mais" repetiu produtos` (anexe print, se ajudar)
- `PER-02 sugestão: o texto está pequeno`

Pode mandar um caso por vez ou um bloco inteiro. Marque `[x]` no que passar.

## Antes de começar

> **A API é a de produção.** Pedidos chegam a estabelecimentos reais, e um PIX pago movimenta dinheiro de verdade. Avaliações e denúncias também ficam registradas.

- [ ] Use uma conta de teste, com um e-mail que você consiga acessar.
- [ ] Faça pedidos somente em um parceiro de teste ou combinado com o estabelecimento, e cancele ao terminar.
- [ ] **Não pague o PIX**, a menos que decida testar com valor real.
- [ ] Escreva `[TESTE]` em observações, comentários, denúncias e motivos de cancelamento.
- [ ] Rode pelo VS Code: **CeLiLac Mobile (API remota - PRODUÇÃO)** (`F5`).

| Aparelho | Usar para |
|:--|:--|
| Simulador iPhone 17 Pro Max | Quase tudo |
| iPhone físico | Scanner (o simulador não tem câmera), ligação e mapa |

Muitas tentativas seguidas de login ou de código podem gerar a mensagem de limite. Aguarde alguns minutos.

## 1. Cadastro, login e sessão (AUT)

- [ ] **AUT-01 Abertura:** abrir o app sem sessão. Esperado: tela de login com a logo CeLiLac.
- [ ] **AUT-02 Campos vazios:** tocar em **Entrar** sem preencher. Esperado: "Preencha e-mail e senha."
- [ ] **AUT-03 Senha errada:** Esperado: "E-mail ou senha incorretos", sem texto técnico.
- [ ] **AUT-04 Validações do cadastro:** testar senha fraca e confirmação diferente. Esperado: avisos nos campos e botão desabilitado.
- [ ] **AUT-05 Consentimento:** preencher tudo sem marcar o consentimento. Esperado: botão desabilitado.
- [ ] **AUT-06 Links legais:** abrir Termos de Uso e Política de Privacidade pelo cadastro e voltar. Esperado: o formulário continua preenchido.
- [ ] **AUT-07 E-mail já usado:** Esperado: "Este e-mail já possui uma conta. Faça login."
- [ ] **AUT-08 Cadastro válido:** Esperado: entra automaticamente e cai no perfil alimentar inicial.

## 2. Perfil alimentar inicial (ONB)

- [ ] **ONB-01 Sem seleção:** tocar em **Salvar e Começar**. Esperado: pede ao menos uma restrição.
- [ ] **ONB-02 Seleção:** marcar e desmarcar alérgenos e trocar a gravidade. Esperado: o resumo acompanha, com pictogramas.
- [ ] **ONB-03 Gravidade fatal:** salvar com glúten **fatal**. Esperado: aviso sobre revalidar verificações e depois a aba Início.

## 3. Início (INI)

- [ ] **INI-01 Saudação e navegação:** Esperado: "Olá!" ou "Olá, {nome}!" e seis abas (Início, Scanner, Buscar, Parceiros, Pedidos, Perfil).
- [ ] **INI-02 Aviso de e-mail:** com conta não verificada. Esperado: aviso com **Verificar e-mail**.
- [ ] **INI-03 Atalhos:** Scanner, Buscar e Parceiros trocam de aba.
- [ ] **INI-04 Perfil alimentar:** Esperado: mostra as restrições e gravidades que você salvou.
- [ ] **INI-05 Pedidos e recentes** (voltar aqui após os blocos 5 e 8): até 3 pedidos em andamento, **Pagar** quando couber, **Ver todos os pedidos** e produtos verificados recentemente.
- [ ] **INI-06 Atualizar:** puxar a tela para baixo. Esperado: recarrega sem apagar o conteúdo.

## 4. Conta e perfil (PER)

Faça PER-01 a PER-03 antes de testar favoritos e pedidos, que podem exigir e-mail verificado.

- [ ] **PER-01 Código errado:** em **Verificar e-mail**, informar 6 dígitos errados. Esperado: "Código incorreto".
- [ ] **PER-02 Reenvio:** tocar em **Reenviar código**. Esperado: confirmação e e-mail recebido.
- [ ] **PER-03 Código certo:** Esperado: aviso some do Início e o Perfil mostra "E-mail verificado".
- [ ] **PER-04 Editar restrições:** adicionar, remover e mudar gravidade; salvar. Esperado: confirmação, e Perfil e Início atualizados.
- [ ] **PER-05 Contaminação cruzada:** ligar e desligar "Aceita traços", salvar e reabrir. Esperado: o valor se mantém.
- [ ] **PER-06 Desativar e reativar:** Esperado: pede confirmação; o status alterna entre INATIVO e ATIVO e o Início mostra "Perfil inativo". **Reative ao final.**
- [ ] **PER-07 Termos e Privacidade:** abrem pelo Perfil.
- [ ] **PER-08 Sair:** pede confirmação e volta ao login.
- [ ] **PER-09 Sessão persistida:** entrar, encerrar o app e abrir de novo. Esperado: continua logado.

## 5. Busca e produto (BUS)

- [ ] **BUS-01 Busca:** por nome e por marca. Esperado: lista coerente.
- [ ] **BUS-02 Sem resultado:** buscar `zzzzzz`. Esperado: mensagem de nenhum produto.
- [ ] **BUS-03 Filtros:** combinar "Evitar glúten", outros e "Somente compatíveis". Esperado: a lista muda e o aviso de que filtros não garantem segurança aparece.
- [ ] **BUS-04 Carregar mais:** numa busca com mais de 20 itens. Esperado: acrescenta sem repetir.
- [ ] **BUS-05 Detalhe:** fotos (deslizar), ingredientes, informado no cadastro, nutricional e certificações.
- [ ] **BUS-06 Veredito:** comparar produtos com e sem o seu alérgeno. Esperado: alerta coerente com o perfil e com justificativa. **Anote qualquer veredito estranho: é o item mais crítico.**
- [ ] **BUS-07 Veredito após mudar o perfil:** trocar as restrições e reabrir o mesmo produto. Esperado: veredito atualizado.
- [ ] **BUS-08 Recentes:** limpar a busca e os filtros. Esperado: "Verificados recentemente" com os produtos abertos (até 8, sem repetição).
- [ ] **BUS-09 Favorito:** marcar o coração, sair, reabrir e desmarcar. Esperado: o estado se mantém.
- [ ] **BUS-10 Avaliação:** enviar nota e comentário `[TESTE]`. Esperado: confirmação e lista atualizada.
- [ ] **BUS-11 Denúncia:** enviar uma com detalhes `[TESTE]`. Esperado: "Denúncia enviada para análise."

## 6. Scanner (SCA), no iPhone físico

- [ ] **SCA-01 Permissão:** primeiro acesso pede a câmera.
- [ ] **SCA-02 Produto cadastrado:** ler o código de um produto do catálogo. Esperado: EAN, nome e veredito igual ao do detalhe.
- [ ] **SCA-03 Produto não cadastrado:** Esperado: "Produto não encontrado" com aviso **neutro**, sem indicar seguro ou perigoso.
- [ ] **SCA-04 Nova leitura:** **Escanear novo produto** reativa a câmera.
- [ ] **SCA-05 Troca de aba:** sair e voltar várias vezes. Esperado: câmera retoma sem travar.
- [ ] **SCA-06 Permissão negada:** negar a câmera nos Ajustes e abrir a aba. Anote o que aparece.

## 7. Parceiros (PAR)

- [ ] **PAR-01 Lista:** carrega e atualiza ao puxar.
- [ ] **PAR-02 Busca:** por nome, cidade e descrição; testar um termo sem resultado.
- [ ] **PAR-03 Detalhe:** tipo PJ/PF, endereço, telefone, atendimento, produtos e avaliações. Parceiro temporariamente fechado mostra aviso.
- [ ] **PAR-04 Produtos do parceiro:** abrir um produto; usar **Carregar mais**, se houver.
- [ ] **PAR-05 Ligar, mapa e copiar** (aparelho físico): abre o discador e o mapa; copiar mostra confirmação.
- [ ] **PAR-06 Favorito:** marcar e desmarcar; o estado se mantém ao reabrir.
- [ ] **PAR-07 Denúncia:** enviar com `[TESTE]`.

## 8. Pedidos (PED)

Leia o aviso de produção antes. O botão **Fazer pedido** só aparece em produto com parceiro e preço.

- [ ] **PED-01 Formulário:** quantidade de 1 a 20 e subtotal acompanhando.
- [ ] **PED-02 Bloqueio de segurança:** tentar pedir um produto incompatível com seu perfil. Esperado: **pedido bloqueado** com a justificativa. Se o pedido for criado, avise na hora e cancele.
- [ ] **PED-03 Perfil inativo:** desativar o perfil e tentar pedir. Anote o resultado (o esperado é pedir a reativação). Reative depois.
- [ ] **PED-04 Criar pedido:** produto compatível, observação `[TESTE]`. Esperado: abre o detalhe com itens e totais.
- [ ] **PED-05 Lista:** o pedido aparece em primeiro na aba Pedidos.
- [ ] **PED-06 Cancelar:** exige motivo. Esperado: status "Cancelado" e motivo visível.

## 9. Pagamento (PAG)

Crie um pedido novo para cada método e cancele ao final.

- [ ] **PAG-01 PIX:** **Pagar** > **Gerar PIX**. Esperado: QR, valor, copia e cola e "Aguardando pagamento...".
- [ ] **PAG-02 Copiar código:** confirmação e código colável em outro app.
- [ ] **PAG-03 Sair e voltar:** mandar o app para segundo plano, retornar e voltar à tela anterior. Esperado: sem travar nem duplicar.
- [ ] **PAG-04 Troco inválido:** em dinheiro, informar valor menor que o total. Esperado: erro no campo.
- [ ] **PAG-05 Dinheiro:** com troco válido (aceita vírgula) ou vazio. Esperado: pagamento registrado.
- [ ] **PAG-06 Cartão na entrega:** pagamento registrado. Se a conta não for elegível, deve orientar a pagar com PIX.
- [ ] **PAG-07 PIX pago** (opcional, **dinheiro real**): confirma sozinho em alguns segundos.

## 10. Recuperação de senha (SEN)

- [ ] **SEN-01 Solicitar:** no login, **Esqueci minha senha**. Esperado: mensagem genérica e e-mail recebido.
- [ ] **SEN-02 E-mail inexistente:** mesma mensagem genérica.
- [ ] **SEN-03 Código errado:** em **Já tenho o código**. Esperado: código inválido.
- [ ] **SEN-04 Redefinir:** com o código certo e senha forte. Esperado: volta ao login com confirmação; a nova senha funciona.

## 11. Robustez (ROB)

- [ ] **ROB-01 Sem internet:** no simulador, desligar a rede do Mac e navegar por Buscar, Parceiros e Pedidos. Esperado: mensagem amigável e **Tentar novamente**.
- [ ] **ROB-02 Reconexão:** religar e tentar novamente. Esperado: recupera sem reiniciar.
- [ ] **ROB-03 Falha não é vazio:** sem rede, o Perfil e o Início **não** podem afirmar que você não tem restrições.
- [ ] **ROB-04 Layout:** testar teclado aberto, textos longos e fonte do sistema ampliada.
- [ ] **ROB-05 Troca de conta:** entrar com outra conta. Esperado: nada do usuário anterior aparece.
- [ ] **ROB-06 Conta de parceiro** (se tiver uma): Esperado: tela "Use o painel web".

## Pendências

### Login biométrico (Face ID / Touch ID / biometria): ainda não implementado

- **Estado (2026-12-09):** plano aprovado em `frontend/mobile-app/PLAN.md`, sem nenhum código escrito. Não há casos de teste a executar ainda.
- **Bloqueio:** a feature depende do SPM/`material_ui` (#128) e do redesign do login (#130). Pela decisão de usar a opção 1 do plano (§9), a branch `feat/mobile-biometric-login` só é criada a partir da `develop` depois que as duas estiverem integradas. Na última verificação, as duas estavam **abertas** e a `origin/develop` não as continha.
- **Para retomar:** confirmar que `origin/develop` contém #128 e #130, criar a branch e seguir o plano (TDD primeiro).
- **Quando existir, acrescentar a este plano:** um bloco de casos (biometria ativada após o login, desbloqueio na abertura, cancelamento caindo para a senha, desativação no Perfil, logout limpando a preferência) e a checagem de VoiceOver e fonte ampliada na tela de login, que só dá para fazer no aparelho.

## Limitações já conhecidas (não precisa reportar)

- Não há tela com a lista de favoritos: o código dela existe, mas nenhum caminho do app leva até ela.
- Cada pedido tem um único produto; não há carrinho.
- Não há cartão de crédito online nem confirmação de entrega.
- O scanner não tem campo para digitar o código manualmente.
- O telefone do parceiro abre o discador, não o WhatsApp. Não há mapa embutido.
- Acabamento visual (tema claro, acessibilidade, estados padronizados) está previsto para a próxima etapa.
- Os Termos de Uso dizem que a verificação de e-mail é obrigatória, mas o login não a exige.
