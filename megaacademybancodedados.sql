-- ============================================================================
-- PROJETO INTEGRADOR I - ETAPA 3
-- Sistema: Mega Academy (Versão 1.0)
-- Responsável: Miguel Ferreira Fernandes
-- ============================================================================

-- ============================================================================
-- 1. CRIAÇÃO DA BASE DE DADOS (CREATE DATABASE)
-- ============================================================================
DROP DATABASE IF EXISTS `mega_academy`;
CREATE DATABASE `mega_academy` DEFAULT CHARACTER SET utf8mb4;
USE `mega_academy`;


-- ============================================================================
-- 2. CRIAÇÃO DAS TABELAS (CREATE TABLE)
-- ============================================================================

-- Tabela 1: Usuários do Sistema (Gerente, Atendente, Financeiro)
CREATE TABLE `usuarios` (
  `id_usuario` INT NOT NULL AUTO_INCREMENT,
  `nome` VARCHAR(100) NOT NULL,
  `login` VARCHAR(50) NOT NULL,
  `senha_hash` VARCHAR(255) NOT NULL,
  `perfil` ENUM('GERENTE', 'ATENDENTE', 'FINANCEIRO') NOT NULL,
  `ativo` BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (`id_usuario`),
  UNIQUE INDEX `uk_login` (`login`)
) ENGINE = InnoDB;

-- Tabela 2: Planos de Mensalidade
CREATE TABLE `planos` (
  `id_plano` INT NOT NULL AUTO_INCREMENT,
  `nome_plano` VARCHAR(80) NOT NULL,
  `valor` DECIMAL(10,2) NOT NULL,
  `duracao_dias` INT NOT NULL,
  `ativo` BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (`id_plano`)
) ENGINE = InnoDB;

-- Tabela 3: Clientes / Alunos
CREATE TABLE `clientes` (
  `id_cliente` INT NOT NULL AUTO_INCREMENT,
  `id_plano_atual` INT NOT NULL,
  `nome` VARCHAR(120) NOT NULL,
  `cpf` VARCHAR(14) NOT NULL,
  `data_nascimento` DATE NOT NULL,
  `endereco` VARCHAR(200) NOT NULL,
  `telefone` VARCHAR(20) NOT NULL,
  `matricula` VARCHAR(20) NOT NULL,
  `biometria_hash` TEXT NULL,
  `status_financeiro` ENUM('ATIVO', 'INADIMPLENTE', 'INATIVO') NOT NULL DEFAULT 'ATIVO',
  `sincronizado` BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (`id_cliente`),
  UNIQUE INDEX `uk_cpf` (`cpf`),
  UNIQUE INDEX `uk_matricula` (`matricula`),
  CONSTRAINT `fk_clientes_planos`
    FOREIGN KEY (`id_plano_atual`) REFERENCES `planos` (`id_plano`)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

-- Tabela 4: Mensalidades
CREATE TABLE `mensalidades` (
  `id_mensalidade` INT NOT NULL AUTO_INCREMENT,
  `id_cliente` INT NOT NULL,
  `id_plano` INT NOT NULL,
  `id_usuario` INT NOT NULL,
  `valor` DECIMAL(10,2) NOT NULL,
  `data_vencimento` DATE NOT NULL,
  `data_pagamento` DATETIME NULL,
  `status` ENUM('PENDENTE', 'PAGO', 'ATRASADO', 'CANCELADO') NOT NULL DEFAULT 'PENDENTE',
  `sincronizado` BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (`id_mensalidade`),
  CONSTRAINT `fk_mensalidades_clientes`
    FOREIGN KEY (`id_cliente`) REFERENCES `clientes` (`id_cliente`)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_mensalidades_planos`
    FOREIGN KEY (`id_plano`) REFERENCES `planos` (`id_plano`)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_mensalidades_usuarios`
    FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

-- Tabela 5: Registros de Acesso (Portaria)
CREATE TABLE `registros_acesso` (
  `id_registro` INT NOT NULL AUTO_INCREMENT,
  `id_cliente` INT NOT NULL,
  `data_hora_entrada` DATETIME NOT NULL,
  `data_hora_saida` DATETIME NULL,
  `metodo_acesso` ENUM('CPF', 'MATRICULA', 'BIOMETRIA') NOT NULL,
  `status_validacao` ENUM('LIBERADO', 'ALERTA_INADIMPLENTE', 'BLOQUEADO') NOT NULL,
  `sincronizado` BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (`id_registro`),
  CONSTRAINT `fk_acesso_clientes`
    FOREIGN KEY (`id_cliente`) REFERENCES `clientes` (`id_cliente`)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

-- Tabela 6: Produtos (Suplementos)
CREATE TABLE `produtos` (
  `id_produto` INT NOT NULL AUTO_INCREMENT,
  `nome` VARCHAR(100) NOT NULL,
  `categoria` VARCHAR(60) NOT NULL,
  `preco_venda` DECIMAL(10,2) NOT NULL,
  `quantidade_estoque` INT NOT NULL DEFAULT 0,
  `data_entrega` DATE NULL,
  `observacoes` TEXT NULL,
  `sincronizado` BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (`id_produto`)
) ENGINE = InnoDB;

-- Tabela 7: Vendas (PDV)
CREATE TABLE `vendas` (
  `id_venda` INT NOT NULL AUTO_INCREMENT,
  `id_cliente` INT NULL,
  `id_usuario` INT NOT NULL,
  `data_hora_venda` DATETIME NOT NULL,
  `valor_total` DECIMAL(10,2) NOT NULL,
  `forma_pagamento` ENUM('DINHEIRO', 'PIX', 'CARTAO_CREDITO', 'CARTAO_DEBITO') NOT NULL,
  `sincronizado` BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (`id_venda`),
  CONSTRAINT `fk_vendas_clientes`
    FOREIGN KEY (`id_cliente`) REFERENCES `clientes` (`id_cliente`)
    ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_vendas_usuarios`
    FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

-- Tabela 8: Itens da Venda
CREATE TABLE `itens_venda` (
  `id_item` INT NOT NULL AUTO_INCREMENT,
  `id_venda` INT NOT NULL,
  `id_produto` INT NOT NULL,
  `quantidade` INT NOT NULL,
  `preco_unitario` DECIMAL(10,2) NOT NULL,
  `subtotal` DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (`id_item`),
  CONSTRAINT `fk_itens_vendas`
    FOREIGN KEY (`id_venda`) REFERENCES `vendas` (`id_venda`)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_itens_produtos`
    FOREIGN KEY (`id_produto`) REFERENCES `produtos` (`id_produto`)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE = InnoDB;

-- Tabela 9: Fluxo de Caixa
CREATE TABLE `fluxo_caixa` (
  `id_caixa` INT NOT NULL AUTO_INCREMENT,
  `id_usuario` INT NOT NULL,
  `id_mensalidade` INT NULL,
  `id_venda` INT NULL,
  `tipo_movimentacao` ENUM('ENTRADA', 'SAIDA') NOT NULL,
  `origem` ENUM('MENSALIDADE', 'VENDA_PRODUTO', 'DESPESA', 'OUTROS') NOT NULL,
  `descricao` VARCHAR(150) NOT NULL,
  `valor` DECIMAL(10,2) NOT NULL,
  `data_hora` DATETIME NOT NULL,
  `sincronizado` BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (`id_caixa`),
  CONSTRAINT `fk_caixa_usuarios`
    FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_caixa_mensalidades`
    FOREIGN KEY (`id_mensalidade`) REFERENCES `mensalidades` (`id_mensalidade`)
    ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_caixa_vendas`
    FOREIGN KEY (`id_venda`) REFERENCES `vendas` (`id_venda`)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE = InnoDB;


-- ============================================================================
-- 3. INSERÇÃO DE DADOS NAS TABELAS (INSERT INTO - 5 registros por tabela)
-- ============================================================================

-- 3.1. Inserindo 5 Usuários
INSERT INTO `usuarios` (`nome`, `login`, `senha_hash`, `perfil`, `ativo`) VALUES
('Miguel Ferreira Fernandes', 'miguel.gerente', 'gerencia123456', 'GERENTE', TRUE),
('Ana Luiza', 'ana.atendente', 'anaatendente123456', 'ATENDENTE', TRUE),
('Lucas Eduardo', 'lucas.fin', 'lucasfinancas123456', 'FINANCEIRO', TRUE),
('Juliana Mendes', 'juliana.atendente', 'juliananoite123456', 'ATENDENTE', TRUE),
('William Mendes', 'william.teste', 'williamestagio123', 'ATENDENTE', FALSE);

-- 3.2. Inserindo 5 Planos
INSERT INTO `planos` (`nome_plano`, `valor`, `duracao_dias`, `ativo`) VALUES
('Mensal Musculação', 99.90, 30, TRUE),
('Trimestral Fit', 269.90, 90, TRUE),
('Semestral Mega', 499.90, 180, TRUE),
('Anual VIP Total', 899.90, 365, TRUE),
('Plano Experimental 15 Dias', 49.90, 15, FALSE);

-- 3.3. Inserindo 5 Clientes
-- >>> SUBSTITUA OS NOMES ENTRE ASPAS SIMPLES ABAIXO PELOS NOMES DOS SEUS CLIENTES <<<
INSERT INTO `clientes` (`id_plano_atual`, `nome`, `cpf`, `data_nascimento`, `endereco`, `telefone`, `matricula`, `biometria_hash`, `status_financeiro`, `sincronizado`) VALUES
(1, 'Daniel Moreira da Silva', '123.456.789-00', '1995-03-15', 'Rua das Flores, 120 - Centro', '(11) 99999-1111', 'MAT-2025-001', 'bio_hash_001', 'ATIVO', TRUE),
(2, 'Julia Costa Cristina', '676.767.676-67', '1990-07-22', 'Av. Brasil, 450 - Jardim Paulista', '(11) 98888-2222', 'MAT-2025-002', 'bio_hash_002', 'ATIVO', TRUE),
(3, 'Emanuel Schmidt Fernandes', '135.791.246-67', '2001-11-05', 'Rua Amazonas, 88 - Vila Nova', '(11) 97777-3333', 'MAT-2025-003', 'bio_hash_003', 'INADIMPLENTE', FALSE),
(4, 'Asafe Pereira da Costa', '468.024.680-67', '1988-01-30', 'Rua Sete de Setembro, 310 - Centro', '(11) 96666-4444', 'MAT-2025-004', 'bio_hash_004', 'ATIVO', TRUE),
(5, 'Luiz Claudio Moreira Fernandes', '146.087.635-67', '2008-08-30', 'Av. Independência, 700 - Bela Vista', '(11) 95555-5555', 'MAT-2025-005', NULL, 'INATIVO', FALSE);

-- 3.4. Inserindo 5 Mensalidades
INSERT INTO `mensalidades` (`id_cliente`, `id_plano`, `id_usuario`, `valor`, `data_vencimento`, `data_pagamento`, `status`, `sincronizado`) VALUES
(1, 1, 2, 99.90, '2025-05-10', '2025-05-08 09:15:00', 'PAGO', TRUE),
(2, 2, 3, 269.90, '2025-05-15', '2025-05-14 14:30:00', 'PAGO', TRUE),
(3, 3, 2, 499.90, '2025-04-20', NULL, 'ATRASADO', FALSE),
(4, 4, 3, 899.90, '2025-06-01', NULL, 'PENDENTE', TRUE),
(5, 5, 4, 49.90, '2025-03-10', NULL, 'CANCELADO', FALSE);

-- 3.5. Inserindo 5 Registros de Acesso (Portaria)
INSERT INTO `registros_acesso` (`id_cliente`, `data_hora_entrada`, `data_hora_saida`, `metodo_acesso`, `status_validacao`, `sincronizado`) VALUES
(1, '2025-05-12 07:05:00', '2025-05-12 08:20:00', 'BIOMETRIA', 'LIBERADO', TRUE),
(2, '2025-05-12 08:10:00', '2025-05-12 09:30:00', 'CPF', 'LIBERADO', TRUE),
(3, '2025-05-12 18:00:00', NULL, 'MATRICULA', 'ALERTA_INADIMPLENTE', FALSE),
(4, '2025-05-12 19:15:00', '2025-05-12 20:40:00', 'BIOMETRIA', 'LIBERADO', TRUE),
(5, '2025-05-12 20:00:00', NULL, 'CPF', 'BLOQUEADO', FALSE);

-- 3.6. Inserindo 5 Produtos (Suplementos)
INSERT INTO `produtos` (`nome`, `categoria`, `preco_venda`, `quantidade_estoque`, `data_entrega`, `observacoes`, `sincronizado`) VALUES
('Whey Protein Concentrado 900g', 'Proteínas', 129.90, 25, '2025-05-01', 'Sabor Chocolate Belga', TRUE),
('Creatina Monohidratada 300g', 'Aminoácidos', 89.90, 40, '2025-05-01', '100% pura importada', TRUE),
('Pré-Treino Mega Energy 300g', 'Termogênicos/Pré-Treino', 109.90, 15, '2025-05-03', 'Sabor Frutas Vermelhas', TRUE),
('BCAA 2400mg 120 Cápsulas', 'Aminoácidos', 64.90, 30, '2025-05-05', 'Recuperação muscular', TRUE),
('Barra Proteica Pack 12un', 'Snacks', 79.90, 10, '2025-05-06', 'Lote promocional próximo ao vencimento', FALSE);

-- 3.7. Inserindo 5 Vendas (PDV)
INSERT INTO `vendas` (`id_cliente`, `id_usuario`, `data_hora_venda`, `valor_total`, `forma_pagamento`, `sincronizado`) VALUES
(1, 2, '2025-05-12 08:25:00', 129.90, 'PIX', TRUE),
(2, 2, '2025-05-12 09:35:00', 179.80, 'CARTAO_CREDITO', TRUE),
(NULL, 4, '2025-05-12 17:40:00', 109.90, 'DINHEIRO', FALSE),
(4, 4, '2025-05-12 20:45:00', 64.90, 'CARTAO_DEBITO', TRUE),
(5, 4, '2025-05-12 21:00:00', 79.90, 'DINHEIRO', FALSE);

-- 3.8. Inserindo 5 Itens da Venda
INSERT INTO `itens_venda` (`id_venda`, `id_produto`, `quantidade`, `preco_unitario`, `subtotal`) VALUES
(1, 1, 1, 129.90, 129.90),
(2, 2, 2, 89.90, 179.80),
(3, 3, 1, 109.90, 109.90),
(4, 4, 1, 64.90, 64.90),
(5, 5, 1, 79.90, 79.90);

-- 3.9. Inserindo 5 Movimentações no Fluxo de Caixa
INSERT INTO `fluxo_caixa` (`id_usuario`, `id_mensalidade`, `id_venda`, `tipo_movimentacao`, `origem`, `descricao`, `valor`, `data_hora`, `sincronizado`) VALUES
(2, 1, NULL, 'ENTRADA', 'MENSALIDADE', 'Recebimento mensalidade plano básico', 99.90, '2025-05-08 09:15:00', TRUE),
(3, 2, NULL, 'ENTRADA', 'MENSALIDADE', 'Recebimento plano trimestral', 269.90, '2025-05-14 14:30:00', TRUE),
(2, NULL, 1, 'ENTRADA', 'VENDA_PRODUTO', 'Venda de Whey Protein 900g', 129.90, '2025-05-12 08:25:00', TRUE),
(3, NULL, NULL, 'SAIDA', 'DESPESA', 'Compra de galões de água e limpeza', 150.00, '2025-05-12 12:00:00', TRUE),
(4, NULL, 5, 'ENTRADA', 'VENDA_PRODUTO', 'Venda de Barra Proteica Pack', 79.90, '2025-05-12 21:00:00', FALSE);


-- ============================================================================
-- 4. EXIBIÇÃO DOS DADOS (SELECT geral e SELECT com WHERE em todas as tabelas)
-- ============================================================================

-- Tabela: usuarios
SELECT * FROM `usuarios`;
SELECT `id_usuario`, `nome`, `perfil` FROM `usuarios` WHERE `perfil` = 'ATENDENTE' AND `ativo` = TRUE;

-- Tabela: planos
SELECT * FROM `planos`;
SELECT `nome_plano`, `valor` FROM `planos` WHERE `valor` <= 300.00 AND `ativo` = TRUE;

-- Tabela: clientes
SELECT * FROM `clientes`;
SELECT `id_cliente`, `nome`, `matricula`, `status_financeiro` FROM `clientes` WHERE `status_financeiro` = 'INADIMPLENTE';

-- Tabela: mensalidades
SELECT * FROM `mensalidades`;
SELECT * FROM `mensalidades` WHERE `status` = 'PAGO';

-- Tabela: registros_acesso
SELECT * FROM `registros_acesso`;
SELECT * FROM `registros_acesso` WHERE `metodo_acesso` = 'BIOMETRIA';

-- Tabela: produtos
SELECT * FROM `produtos`;
SELECT `nome`, `preco_venda`, `quantidade_estoque` FROM `produtos` WHERE `categoria` = 'Aminoácidos';

-- Tabela: vendas
SELECT * FROM `vendas`;
SELECT * FROM `vendas` WHERE `forma_pagamento` = 'PIX';

-- Tabela: itens_venda
SELECT * FROM `itens_venda`;
SELECT * FROM `itens_venda` WHERE `quantidade` >= 2;

-- Tabela: fluxo_caixa
SELECT * FROM `fluxo_caixa`;
SELECT `descricao`, `valor`, `data_hora` FROM `fluxo_caixa` WHERE `tipo_movimentacao` = 'SAIDA';


-- ============================================================================
-- 5. EDIÇÃO DOS DADOS (UPDATE em todas as tabelas)
-- ============================================================================

-- 5.1. Atualizar usuário (ativar ou alterar nome/perfil)
UPDATE `usuarios` SET `nome` = 'Ana Paula Silva (Recepção)' WHERE `id_usuario` = 2;

-- 5.2. Atualizar valor de um plano
UPDATE `planos` SET `valor` = 109.90 WHERE `id_plano` = 1;

-- 5.3. Atualizar telefone e status financeiro de um cliente após pagamento
UPDATE `clientes` SET `telefone` = '(11) 97777-0000', `status_financeiro` = 'ATIVO' WHERE `id_cliente` = 3;

-- 5.4. Atualizar status da mensalidade atrasada para PAGO
UPDATE `mensalidades` SET `status` = 'PAGO', `data_pagamento` = '2025-05-15 10:00:00', `sincronizado` = TRUE WHERE `id_mensalidade` = 3;

-- 5.5. Registrar horário de saída de um aluno na portaria
UPDATE `registros_acesso` SET `data_hora_saida` = '2025-05-12 19:10:00', `sincronizado` = TRUE WHERE `id_registro` = 3;

-- 5.6. Atualizar preço e estoque de um suplemento
UPDATE `produtos` SET `preco_venda` = 134.90, `quantidade_estoque` = 24 WHERE `id_produto` = 1;

-- 5.7. Atualizar forma de pagamento e status de sincronização de uma venda offline
UPDATE `vendas` SET `forma_pagamento` = 'PIX', `sincronizado` = TRUE WHERE `id_venda` = 3;

-- 5.8. Atualizar quantidade e subtotal de um item de venda
UPDATE `itens_venda` SET `quantidade` = 2, `subtotal` = 129.80 WHERE `id_item` = 4;

-- 5.9. Atualizar descrição de uma movimentação no fluxo de caixa
UPDATE `fluxo_caixa` SET `descricao` = 'Compra de galões de água, papel e álcool' WHERE `id_caixa` = 4;


-- ============================================================================
-- 6. EXCLUSÃO DOS DADOS (DELETE em todas as tabelas)
-- ============================================================================
-- Obs.: Executado na ordem de dependências (filhas primeiro, pais depois)

-- 6.1. Remover registro de fluxo_caixa
DELETE FROM `fluxo_caixa` WHERE `id_caixa` = 5;

-- 6.2. Remover registro de itens_venda
DELETE FROM `itens_venda` WHERE `id_item` = 5;

-- 6.3. Remover registro de vendas
DELETE FROM `vendas` WHERE `id_venda` = 5;

-- 6.4. Remover registro de registros_acesso
DELETE FROM `registros_acesso` WHERE `id_registro` = 5;

-- 6.5. Remover registro de mensalidades
DELETE FROM `mensalidades` WHERE `id_mensalidade` = 5;

-- 6.6. Remover registro de produtos
DELETE FROM `produtos` WHERE `id_produto` = 5;

-- 6.7. Remover registro de clientes
DELETE FROM `clientes` WHERE `id_cliente` = 5;

-- 6.8. Remover registro de planos
DELETE FROM `planos` WHERE `id_plano` = 5;

-- 6.9. Remover registro de usuarios
DELETE FROM `usuarios` WHERE `id_usuario` = 5;