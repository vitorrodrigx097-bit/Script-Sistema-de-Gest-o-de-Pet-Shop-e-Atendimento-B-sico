
-- DDL: CRIAÇÃO DO ESQUEMA PARA O MINIMUNDO PET SHOP

-- 1. Tabela DONO
CREATE TABLE DONO (
    ID_Dono INT PRIMARY KEY AUTO_INCREMENT, -- Chave Primária
    Nome VARCHAR(255) NOT NULL,
    CPF VARCHAR(14) UNIQUE NOT NULL,       -- Chave Candidata Única
    Telefone VARCHAR(15),
    Endereco VARCHAR(255)
);

-- 2. Tabela SERVICO
CREATE TABLE SERVICO (
    ID_Servico INT PRIMARY KEY AUTO_INCREMENT, -- Chave Primária
    Nome_Servico VARCHAR(100) NOT NULL,
    Preco_Base DECIMAL(10, 2) NOT NULL
);

-- 3. Tabela PET
CREATE TABLE PET (
    ID_Pet INT PRIMARY KEY AUTO_INCREMENT, -- Chave Primária
    ID_Dono INT NOT NULL,
    Nome VARCHAR(255) NOT NULL,
    Raca VARCHAR(100),
    Cor VARCHAR(50),
    Data_Nascimento DATE,
    
    -- Chave Estrangeira (Relacionamento 1:N com DONO)
    FOREIGN KEY (ID_Dono) REFERENCES DONO(ID_Dono)
);

-- 4. Tabela AGENDAMENTO
CREATE TABLE AGENDAMENTO (
    ID_Agendamento INT PRIMARY KEY AUTO_INCREMENT, -- Chave Primária Substituta
    ID_Pet INT NOT NULL,
    ID_Servico INT NOT NULL,
    Data_Hora DATETIME NOT NULL,
    Valor_Final_Cobrado DECIMAL(10, 2),
    Observacoes TEXT, -- Dado Não Estruturado (texto livre)
    
    -- Chaves Estrangeiras (Resolvem a relação N:N entre PET e SERVICO)
    FOREIGN KEY (ID_Pet) REFERENCES PET(ID_Pet),
    FOREIGN KEY (ID_Servico) REFERENCES SERVICO(ID_Servico)
);
2. ➕ Script DML: Inserção de Dados (INSERT)
Estes comandos DML (Data Manipulation Language) inserem os dados iniciais nas tabelas, povoando o banco para testes. A ordem é crucial para respeitar as chaves estrangeiras.

A. Inserção em DONO e SERVICO (Tabelas Independentes)
SQL

-- DML: INSERÇÃO DE DADOS INICIAIS

-- Inserção na Tabela DONO
INSERT INTO DONO (Nome, CPF, Telefone, Endereco) VALUES
('Ana Clara Souza', '111.111.111-11', '99111-1111', 'Rua Alfa, 100'),
('Bruno Lima', '222.222.222-22', '99222-2222', 'Avenida Beta, 200'),
('Carlos Rocha', '333.333.333-33', '99333-3333', 'Rua Gama, 300');

-- Inserção na Tabela SERVICO
INSERT INTO SERVICO (Nome_Servico, Preco_Base) VALUES
('Banho Padrão', 50.00),
('Tosa Higiênica', 30.00),
('Tosa Completa', 80.00),
('Consulta Veterinária', 120.00);
B. Inserção em PET (Depende de DONO)
SQL

-- Inserção na Tabela PET (Assumindo ID_Dono 1, 2 e 3)
INSERT INTO PET (ID_Dono, Nome, Raca, Cor, Data_Nascimento) VALUES
(1, 'Rex', 'Poodle', 'Branco', '2022-05-15'),
(1, 'Luna', 'Shih Tzu', 'Marrom', '2023-01-20'),
(2, 'Thor', 'Golden Retriever', 'Dourado', '2021-11-10'),
(3, 'Miau', 'Siamês', 'Creme', '2024-03-01');
C. Inserção em AGENDAMENTO (Depende de PET e SERVICO)
SQL

-- Inserção na Tabela AGENDAMENTO (Assumindo IDs de Pet e Servico)
INSERT INTO AGENDAMENTO (ID_Pet, ID_Servico, Data_Hora, Valor_Final_Cobrado, Observacoes) VALUES
(1, 1, '2025-10-20 10:00:00', 50.00, 'Tudo ok.'),        -- Rex (ID 1) fez Banho Padrão (ID 1)
(2, 2, '2025-10-20 14:30:00', 30.00, 'Tosa com laço rosa.'), -- Luna (ID 2) fez Tosa Higiênica (ID 2)
(3, 3, '2025-10-21 09:00:00', 95.00, 'Extra: remoção de nós.'), -- Thor (ID 3) fez Tosa Completa (ID 3)
(3, 4, '2025-11-05 16:00:00', 120.00, 'Revisão anual.'), -- Thor (ID 3) fez Consulta Veterinária (ID 4)
(4, 1, '2025-11-05 10:30:00', 50.00, 'Gato agitado.'), -- Miau (ID 4) fez Banho Padrão (ID 1)
(1, 1, '2025-11-15 11:00:00', 50.00, 'Banho de rotina.'); -- Rex (ID 1) fez Banho Padrão (ID 1) novamente
3. 🔎 Script DML: Consultas (SELECT)
1. Consulta Básica com Filtro (WHERE e ORDER BY)
Lista todos os agendamentos de Outubro de 2025, ordenados pela data e hora.

SQL

SELECT 
    ID_Agendamento, Data_Hora, Valor_Final_Cobrado 
FROM 
    AGENDAMENTO
WHERE 
    Data_Hora >= '2025-10-01' AND Data_Hora < '2025-11-01'
ORDER BY 
    Data_Hora ASC;
2. Consulta com Agregação e Junção (JOIN e COUNT)
Mostra quantos serviços cada Pet realizou, juntando dados de AGENDAMENTO e PET.

SQL

SELECT 
    P.Nome AS Nome_Pet,
    P.Raca,
    COUNT(A.ID_Agendamento) AS Total_Servicos
FROM 
    AGENDAMENTO A
JOIN 
    PET P ON A.ID_Pet = P.ID_Pet
GROUP BY 
    P.ID_Pet, P.Nome, P.Raca
ORDER BY 
    Total_Servicos DESC;
3. Consulta Completa com Múltiplos JOIN (Histórico Completo)
Mostra o nome do Dono, o Pet, o Serviço realizado, e a data, filtrando por raça.

SQL

SELECT 
    D.Nome AS Nome_Dono,
    P.Nome AS Nome_Pet,
    S.Nome_Servico,
    A.Data_Hora
FROM 
    AGENDAMENTO A
JOIN 
    PET P ON A.ID_Pet = P.ID_Pet
JOIN 
    DONO D ON P.ID_Dono = D.ID_Dono
JOIN
    SERVICO S ON A.ID_Servico = S.ID_Servico
WHERE 
    P.Raca = 'Poodle'
ORDER BY 
    A.Data_Hora DESC;
4. Consulta com LIMIT e ORDER BY
Encontra o serviço mais caro do catálogo.

SQL

SELECT 
    Nome_Servico, 
    Preco_Base
FROM 
    SERVICO
ORDER BY 
    Preco_Base DESC
LIMIT 1;
4. ✍️ Script DML: Atualização e Exclusão (UPDATE e DELETE)
Estes comandos DML demonstram a manipulação de dados existentes, respeitando as condições de integridade.

A. Comandos UPDATE (3 Exemplos)
Atualizar o preço de um serviço: A Tosa Completa foi reajustada para 90.00.

SQL

UPDATE SERVICO
SET Preco_Base = 90.00
WHERE Nome_Servico = 'Tosa Completa';
Atualizar o telefone de um dono: Ana Clara mudou de número.

SQL

UPDATE DONO
SET Telefone = '99111-5555'
WHERE Nome = 'Ana Clara Souza';
Atualizar o valor final de um agendamento: O agendamento de Thor (Tosa Completa) teve um desconto aplicado.

SQL

UPDATE AGENDAMENTO
SET Valor_Final_Cobrado = 90.00 -- Valor original era 95.00
WHERE ID_Agendamento = 3;
B. Comandos DELETE (3 Exemplos)
Deletar um agendamento específico: Um agendamento recente do Rex foi cancelado.

SQL

-- Este DELETE depende do ID_Agendamento específico inserido na seção 2.C
DELETE FROM AGENDAMENTO
WHERE ID_Agendamento = 6;
Deletar um serviço que nunca foi usado: (Exemplo hipotético, assumindo que ID 4 não tenha dependentes ou limpando agendamentos primeiro) ⚠️ATENÇÃO: Para deletar um SERVICO que foi agendado, você precisaria primeiro deletar todos os AGENDAMENTOS que dependem dele (ou configurar a FK para ON DELETE CASCADE). No nosso modelo, a integridade é forçada.

SQL

-- Este comando falhará se houver AGENDAMENTOS com ID_Servico = 4. 
-- Para ter sucesso, precisamos de um serviço sem dependentes.
-- Vamos criar um serviço temporário para deletar:
INSERT INTO SERVICO (Nome_Servico, Preco_Base) VALUES ('Aromaterapia', 20.00);

-- Agora deletamos o serviço recém-criado (ID = 5, assumindo 4 serviços iniciais)
DELETE FROM SERVICO
WHERE Nome_Servico = 'Aromaterapia';
Deletar um dono e todos os seus pets (após limpar os agendamentos): O dono Carlos Rocha (ID 3) encerrou o cadastro. ⚠️ATENÇÃO: Esta operação exige limpar as dependências em AGENDAMENTO e PET antes de deletar o DONO.

SQL

-- Passo 1: Limpar os AGENDAMENTOS que envolvem os pets do Dono ID 3 (Thor e Miau)
DELETE FROM AGENDAMENTO
WHERE ID_Pet IN (SELECT ID_Pet FROM PET WHERE ID_Dono = 3);

-- Passo 2: Deletar os PETS do Dono ID 3
DELETE FROM PET
WHERE ID_Dono = 3;

-- Passo 3: Deletar o DONO ID 3
DELETE FROM DONO
WHERE ID_Dono = 3;