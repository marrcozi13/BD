-- ==================4===========================
-- SCHEMA DA BASE DE DADOS - BIBLIOTECA UNIVERSITÁRIA
-- Grupo: 63
-- =============================================


-- REMOVER TABELAS EXISTENTES E RECRIAR
DROP TABLE IF EXISTS 
    Aquisicao, Multa, Emprestimo, Reserva, ItemAutor, 
    RecursoDigital, Periodico, Livro, FuncionarioBiblioteca, 
    Docente, Funcionario, Estudante, CopiaItem, ItemBibliografico, 
    Utilizador, Fornecedor, Autor, Biblioteca, Editora CASCADE;

-- 1. EDITORA
CREATE TABLE Editora (
    id_editora SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    morada TEXT,
    telefone VARCHAR(20),
    email VARCHAR(100)
);

-- 2. BIBLIOTECA
CREATE TABLE Biblioteca (
    id_biblioteca SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    morada TEXT,
    telefone VARCHAR(20),
    email VARCHAR(100)
);

-- 3. AUTOR
CREATE TABLE Autor (
    id_autor SERIAL PRIMARY KEY,
    nome_completo VARCHAR(100) NOT NULL,
    data_nascimento DATE,
    nacionalidade VARCHAR(50),
    biografia TEXT
);

-- 4. FORNECEDOR
CREATE TABLE Fornecedor (
    id_fornecedor SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    morada TEXT,
    telefone VARCHAR(20),
    email VARCHAR(100)
);

-- 5. UTILIZADOR (BASE PARA ESTUDANTE/FUNCIONARIO)
CREATE TABLE Utilizador (
    id_utilizador SERIAL PRIMARY KEY,
    nome_completo VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    telefone VARCHAR(20),
    morada TEXT,
    data_registo DATE DEFAULT CURRENT_DATE,
    estado VARCHAR(20) DEFAULT 'Ativo'
);

-- 6. ITEM BIBLIOGRÁFICO (BASE PARA LIVRO/PERIODICO/RECURSO)
CREATE TABLE ItemBibliografico (
    id_item SERIAL PRIMARY KEY,
    titulo VARCHAR(255) NOT NULL,
    isbn VARCHAR(20),
    ano_publicacao INTEGER,
    id_editora INTEGER REFERENCES Editora(id_editora),
    descricao TEXT
);

-- 7. LIVRO (ESPECIALIZAÇÃO - PRECISA DE ITEMBIBLIOGRAFICO)
CREATE TABLE Livro (
    id_item INTEGER PRIMARY KEY REFERENCES ItemBibliografico(id_item),
    numero_paginas INTEGER,
    edicao VARCHAR(50)
);

-- 8. PERIODICO (ESPECIALIZAÇÃO - PRECISA DE ITEMBIBLIOGRAFICO)
CREATE TABLE Periodico (
    id_item INTEGER PRIMARY KEY REFERENCES ItemBibliografico(id_item),
    issn VARCHAR(20),
    volume VARCHAR(20),
    numero VARCHAR(20)
);

-- 9. RECURSO DIGITAL (ESPECIALIZAÇÃO - PRECISA DE ITEMBIBLIOGRAFICO)
CREATE TABLE RecursoDigital (
    id_item INTEGER PRIMARY KEY REFERENCES ItemBibliografico(id_item),
    url VARCHAR(500),
    formato VARCHAR(50),
    tamanho_mb DECIMAL(10,2)
);

-- 10. ESTUDANTE (ESPECIALIZAÇÃO - PRECISA DE UTILIZADOR)
CREATE TABLE Estudante (
    id_utilizador INTEGER PRIMARY KEY REFERENCES Utilizador(id_utilizador),
    numero_estudante VARCHAR(20) UNIQUE NOT NULL,
    curso VARCHAR(100),
    ano_matricula INTEGER
);

-- 11. FUNCIONARIO (ESPECIALIZAÇÃO - PRECISA DE UTILIZADOR)
CREATE TABLE Funcionario (
    id_utilizador INTEGER PRIMARY KEY REFERENCES Utilizador(id_utilizador),
    numero_funcionario VARCHAR(20) UNIQUE NOT NULL,
    departamento VARCHAR(100),
    data_contratacao DATE DEFAULT CURRENT_DATE
);

-- 12. DOCENTE (ESPECIALIZAÇÃO - PRECISA DE FUNCIONARIO)
CREATE TABLE Docente (
    id_utilizador INTEGER PRIMARY KEY REFERENCES Funcionario(id_utilizador),
    categoria VARCHAR(50),
    area_ensino VARCHAR(100)
);

-- 13. FUNCIONARIO BIBLIOTECA (ESPECIALIZAÇÃO - PRECISA DE FUNCIONARIO)
CREATE TABLE FuncionarioBiblioteca (
    id_utilizador INTEGER PRIMARY KEY REFERENCES Funcionario(id_utilizador),
    funcao VARCHAR(50),
    turno VARCHAR(20)
);

-- 14. ITEM AUTOR
CREATE TABLE ItemAutor (
    id_item INTEGER REFERENCES ItemBibliografico(id_item),
    id_autor INTEGER REFERENCES Autor(id_autor),
    funcao VARCHAR(100) DEFAULT 'Autor',
    ordem_autor SMALLINT DEFAULT 1,
    PRIMARY KEY (id_item, id_autor)
);

-- 15. COPIA ITEM
CREATE TABLE CopiaItem (
    id_copia SERIAL PRIMARY KEY,
    id_item INTEGER NOT NULL REFERENCES ItemBibliografico(id_item),
    id_biblioteca INTEGER NOT NULL REFERENCES Biblioteca(id_biblioteca),
    codigo_barras VARCHAR(50) UNIQUE NOT NULL,
    estado VARCHAR(50) DEFAULT 'Disponivel',
    localizacao VARCHAR(100),
    data_aquisicao DATE DEFAULT CURRENT_DATE
);

-- 16. EMPRESTIMO
CREATE TABLE Emprestimo (
    id_emprestimo SERIAL PRIMARY KEY,
    id_utilizador INTEGER NOT NULL REFERENCES Utilizador(id_utilizador),
    id_copia INTEGER NOT NULL REFERENCES CopiaItem(id_copia),
    data_emprestimo DATE DEFAULT CURRENT_DATE,
    data_devolucao_prevista DATE NOT NULL,
    data_devolucao_real DATE,
    renovacoes SMALLINT DEFAULT 0,
    estado VARCHAR(20) DEFAULT 'Ativo'
);

-- 17. RESERVA
CREATE TABLE Reserva (
    id_reserva SERIAL PRIMARY KEY,
    id_utilizador INTEGER NOT NULL REFERENCES Utilizador(id_utilizador),
    id_item INTEGER NOT NULL REFERENCES ItemBibliografico(id_item),
    data_reserva TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    validade TIMESTAMP NOT NULL,
    estado VARCHAR(20) DEFAULT 'Ativa'
);

-- 18. MULTA
CREATE TABLE Multa (
    id_multa SERIAL PRIMARY KEY,
    id_emprestimo INTEGER NOT NULL REFERENCES Emprestimo(id_emprestimo),
    valor DECIMAL(10,2) NOT NULL,
    data_criacao DATE DEFAULT CURRENT_DATE,
    data_pagamento DATE,
    estado VARCHAR(20) DEFAULT 'Pendente',
    motivo VARCHAR(100) DEFAULT 'Atraso devolucao'
);

-- 19. AQUISICAO
CREATE TABLE Aquisicao (
    id_aquisicao SERIAL PRIMARY KEY,
    id_fornecedor INTEGER REFERENCES Fornecedor(id_fornecedor),
    id_item INTEGER REFERENCES ItemBibliografico(id_item),
    data_aquisicao DATE DEFAULT CURRENT_DATE,
    quantidade INTEGER NOT NULL,
    preco_unitario DECIMAL(10,2),
    total DECIMAL(10,2)
);



-- TRIGGER 1: Atualizar estado da cópia automaticamente
CREATE OR REPLACE FUNCTION atualizar_estado_copia()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE CopiaItem SET estado = 'Emprestado' WHERE id_copia = NEW.id_copia;
    ELSIF TG_OP = 'UPDATE' AND NEW.estado = 'Concluido' THEN
        UPDATE CopiaItem SET estado = 'Disponivel' WHERE id_copia = NEW.id_copia;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_estado_copia
    AFTER INSERT OR UPDATE ON Emprestimo
    FOR EACH ROW
    EXECUTE FUNCTION atualizar_estado_copia();

-- TRIGGER 2: Criar multa automaticamente por atraso
CREATE OR REPLACE FUNCTION criar_multa_automatica()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.data_devolucao_real > NEW.data_devolucao_prevista THEN
        INSERT INTO Multa (id_emprestimo, valor, motivo)
        VALUES (NEW.id_emprestimo, 5.00, 'Atraso na devolução');
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_multa_automatica
    AFTER UPDATE ON Emprestimo
    FOR EACH ROW
    EXECUTE FUNCTION criar_multa_automatica();

-- TRIGGER 3: Validar reservas de utilizadores
CREATE OR REPLACE FUNCTION validar_reserva()
RETURNS TRIGGER AS $$
DECLARE
    multas_pendentes INTEGER;
BEGIN
    SELECT COUNT(*) INTO multas_pendentes
    FROM Multa m
    JOIN Emprestimo e ON m.id_emprestimo = e.id_emprestimo
    WHERE e.id_utilizador = NEW.id_utilizador AND m.estado = 'Pendente';
    
    IF multas_pendentes > 0 THEN
        RAISE EXCEPTION 'Utilizador tem multas pendentes. Não pode fazer reservas.';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_validar_reserva
    BEFORE INSERT ON Reserva
    FOR EACH ROW
    EXECUTE FUNCTION validar_reserva();



-- Ver todas as tabelas criadas
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;


-- Ver todos os triggers criados
SELECT trigger_name, event_manipulation, event_object_table
FROM information_schema.triggers 
WHERE trigger_schema = 'public';