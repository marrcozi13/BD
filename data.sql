

-- =============================================
-- POPULAÇÃO DE DADOS - BIBLIOTECA UNIVERSITÁRIA
-- =============================================

-- LIMPAR TODOS OS DADOS EXISTENTES
TRUNCATE TABLE 
    Aquisicao, Multa, Emprestimo, Reserva, ItemAutor, 
    RecursoDigital, Periodico, Livro, FuncionarioBiblioteca, 
    Docente, Funcionario, Estudante, CopiaItem, ItemBibliografico, 
    Utilizador, Fornecedor, Autor, Biblioteca, Editora 
RESTART IDENTITY CASCADE;

-- 1. EDITORAS (15 Registos) - FIXOS
INSERT INTO Editora (nome, morada, telefone, email) VALUES
('Porto Editora', 'Rua do Campo Alegre 91, 4150-179 Porto', '223709800', 'info@portoeditora.pt'),
('Leya', 'Av. dos Estados Unidos 56, 1700-167 Lisboa', '218471000', 'comercial@leya.com'),
('Bertrand', 'Rua do Loreto 16, 1200-242 Lisboa', '213476100', 'bertrand@bertrand.pt'),
('Almedina', 'Rua Fernandes Tomás 67, 3000-167 Coimbra', '239851560', 'almedina@almedina.net'),
('Gradiva', 'Rua Almeida e Sousa 21, 1350-007 Lisboa', '213463310', 'editorial@gradiva.pt'),
('Relógio D''Água', 'Rua do Século 79, 1200-433 Lisboa', '213432636', 'editorial@relogiodagua.pt'),
('Dom Quixote', 'Av. de França 66, 1300-327 Lisboa', '213619940', 'domquixote@leya.com'),
('Presença', 'Rua do Século 79, 1200-433 Lisboa', '213432636', 'presenca@presenca.pt'),
('Tinta da China', 'Rua Professor Jorge da Silva Horta 1, 1500-499 Lisboa', '217961010', 'editorial@tintadachina.pt'),
('Orfeu Negro', 'Rua do Século 79, 1200-433 Lisboa', '213432636', 'orfeu@orfeunegro.pt'),
('Edições 70', 'Rua Luciano Cordeiro 63, 1150-215 Lisboa', '213526590', 'edicoes70@edicoes70.pt'),
('Caminho', 'Av. dos Estados Unidos 56, 1700-167 Lisboa', '218471000', 'caminho@leya.com'),
('ASA', 'Rua do Campo Alegre 91, 4150-179 Porto', '223709800', 'asa@asa.pt'),
('Gailivro', 'Rua do Almada 367, 4050-037 Porto', '222054210', 'gailivro@gailivro.pt'),
('Texto Editores', 'Rua Prof. Jorge da Silva Horta 1, 1500-499 Lisboa', '217961010', 'texto@texto.pt');

-- 2. BIBLIOTECAS (8 Registos) - FIXOS
INSERT INTO Biblioteca (nome, morada, telefone, email) VALUES
('Biblioteca Central ULisboa', 'Cidade Universitária, 1749-016 Lisboa', '217967624', 'central@ulisboa.pt'),
('Biblioteca de Ciências FCUL', 'Campo Grande, 1749-016 Lisboa', '217500000', 'biblioteca@ciencias.ulisboa.pt'),
('Biblioteca de Engenharia IST', 'Av. Rovisco Pais 1, 1049-001 Lisboa', '218417000', 'biblioteca@tecnico.ulisboa.pt'),
('Biblioteca de Medicina FMUL', 'Av. Prof. Egas Moniz, 1649-028 Lisboa', '217985100', 'biblioteca@medicina.ulisboa.pt'),
('Biblioteca de Letras FLUL', 'Alameda da Universidade, 1600-214 Lisboa', '217920000', 'biblioteca@letras.ulisboa.pt'),
('Biblioteca de Psicologia FPUL', 'Alameda da Universidade, 1649-013 Lisboa', '217943600', 'biblioteca@psicologia.ulisboa.pt'),
('Biblioteca de Economia ISEG', 'Rua do Quelhas 6, 1200-781 Lisboa', '213922800', 'biblioteca@iseg.ulisboa.pt'),
('Biblioteca de Direito FDUL', 'Alameda da Universidade, 1649-014 Lisboa', '217984600', 'biblioteca@direito.ulisboa.pt');

-- 3. FORNECEDORES (12 Registos) - FIXOS
INSERT INTO Fornecedor (nome, morada, telefone, email) VALUES
('Livraria Bertrand', 'Rua Garrett 73, 1200-203 Lisboa', '213476100', 'fornecedor@bertrand.pt'),
('Livraria Leya', 'Av. dos Estados Unidos 56, 1700-167 Lisboa', '218471000', 'fornecedor@leya.com'),
('Almedina Distribuição', 'Rua Fernandes Tomás 67, 3000-167 Coimbra', '239851560', 'distribuicao@almedina.net'),
('Porto Editora Comercial', 'Rua do Campo Alegre 91, 4150-179 Porto', '223709800', 'comercial@portoeditora.pt'),
('Gradiva Publicações', 'Rua Almeida e Sousa 21, 1350-007 Lisboa', '213463310', 'vendas@gradiva.pt'),
('Wook Distribuição', 'Av. dos Estados Unidos 56, 1700-167 Lisboa', '218471000', 'distribuicao@wook.pt'),
('FNAC Fornecedor', 'Centro Comercial Colombo, 1500-392 Lisboa', '217827400', 'fornecedor@fnac.pt'),
('Bertrand Distribuição', 'Rua do Loreto 16, 1200-242 Lisboa', '213476100', 'distribuicao@bertrand.pt'),
('Bulhosa Livreiros', 'Av. Fontes Pereira de Melo 21, 1050-117 Lisboa', '213548700', 'fornecedor@bulhosa.pt'),
('Livraria Barata', 'Av. de Roma 11-A, 1700-348 Lisboa', '217978240', 'fornecedor@barata.pt'),
('Livraria Buchholz', 'Rua Duque de Palmela 4, 1250-098 Lisboa', '213573638', 'fornecedor@buchholz.pt'),
('Livraria Sá da Costa', 'Rua Garrett 100, 1200-203 Lisboa', '213461050', 'fornecedor@sadacosta.pt');

-- 4. AUTORES (50 Registos) - GERADOS
INSERT INTO Autor (nome_completo, data_nascimento, nacionalidade, biografia)
SELECT 
    'Autor ' || s.id || ' ' || (ARRAY['Silva', 'Santos', 'Oliveira', 'Costa', 'Rodrigues', 'Fernandes', 'Gomes', 'Almeida', 'Pereira', 'Martins'])[floor(random() * 10) + 1],
    DATE '1950-01-01' + (floor(random() * 20000))::int * INTERVAL '1 day',
    (ARRAY['Portuguesa', 'Brasileira', 'Espanhola', 'Francesa', 'Italiana', 'Britânica', 'Alemã', 'Americana'])[floor(random() * 8) + 1],
    'Biografia do autor ' || s.id || ' - escritor reconhecido internacionalmente'
FROM generate_series(1, 50) AS s(id);

-- 5. UTILIZADORES (300 Registos) - GERADOS
INSERT INTO Utilizador (nome_completo, email, password_hash, telefone, morada, data_registo, estado)
SELECT 
    'Utilizador ' || s.id || ' ' || (ARRAY['Silva', 'Santos', 'Oliveira', 'Costa', 'Rodrigues', 'Fernandes', 'Gomes', 'Almeida', 'Pereira', 'Martins'])[floor(random() * 10) + 1],
    'user' || s.id || CASE WHEN s.id <= 200 THEN '@campus.ul.pt' ELSE '@ulisboa.pt' END,
    'hash_' || md5(random()::text),
    '9' || (floor(random() * 90000000 + 10000000))::text,
    'Morada ' || s.id || ', Lisboa',
    DATE '2020-01-01' + (floor(random() * 1500))::int * INTERVAL '1 day',
    (ARRAY['Ativo', 'Inativo'])[floor(random() * 2) + 1]
FROM generate_series(1, 300) AS s(id);

-- 6. ESTUDANTES (200 Registos) - GERADOS - Depende de 'Utilizador'
INSERT INTO Estudante (id_utilizador, numero_estudante, curso, ano_matricula)
SELECT 
    s.id,
    '2023' || lpad(s.id::text, 4, '0'),
    (ARRAY[
        'Engenharia Informática', 'Medicina', 'Direito', 'Arquitetura', 'Economia',
        'Psicologia', 'Biologia', 'História', 'Matemática', 'Física',
        'Química', 'Geografia', 'Letras', 'Filosofia', 'Sociologia',
        'Engenharia Civil', 'Engenharia Mecânica', 'Engenharia Electrotécnica',
        'Medicina Dentária', 'Farmácia', 'Enfermagem', 'Gestão', 'Marketing'
    ])[floor(random() * 23) + 1],
    2020 + floor(random() * 4)::int
FROM generate_series(1, 200) AS s(id);

-- 7. FUNCIONÁRIOS (100 Registos) - GERADOS - Depende de 'Utilizador'
INSERT INTO Funcionario (id_utilizador, numero_funcionario, departamento, data_contratacao)
SELECT 
    200 + s.id,
    'FUNC' || lpad(s.id::text, 4, '0'),
    (ARRAY[
        'Departamento de Informática', 'Departamento de Medicina', 'Departamento de Direito',
        'Departamento de Arquitetura', 'Departamento de Economia', 'Biblioteca Central',
        'Biblioteca de Ciências', 'Biblioteca de Engenharia', 'Biblioteca de Medicina',
        'Biblioteca de Letras', 'Departamento de Química', 'Departamento de Biologia',
        'Departamento de História', 'Departamento de Matemática', 'Departamento de Física'
    ])[floor(random() * 15) + 1],
    DATE '2010-01-01' + (floor(random() * 5000))::int * INTERVAL '1 day'
FROM generate_series(1, 100) AS s(id);

-- 8. DOCENTES (30 Registos) - GERADOS - Depende de 'Funcionario'
INSERT INTO Docente (id_utilizador, categoria, area_ensino)
SELECT 
    200 + s.id,
    (ARRAY['Professor Associado', 'Professor Catedrático', 'Professor Auxiliar'])[floor(random() * 3) + 1],
    (ARRAY[
        'Inteligência Artificial', 'Cardiologia', 'Direito Civil', 'Urbanismo', 'Macroeconomia',
        'Química Orgânica', 'Biologia Molecular', 'História Medieval', 'Matemática Aplicada',
        'Física Quântica', 'Psicologia Clínica', 'Sociologia Urbana', 'Filosofia Política'
    ])[floor(random() * 13) + 1]
FROM generate_series(1, 30) AS s(id);

-- 9. FUNCIONÁRIOS BIBLIOTECA (20 Registos) - GERADOS - Depende de 'Funcionario'
INSERT INTO FuncionarioBiblioteca (id_utilizador, funcao, turno)
SELECT 
    230 + s.id,
    (ARRAY['Bibliotecário Chefe', 'Assistente Biblioteca', 'Técnico Documentação', 'Auxiliar Biblioteca', 'Gestor Acervo'])[floor(random() * 5) + 1],
    (ARRAY['Manhã', 'Tarde', 'Noite'])[floor(random() * 3) + 1]
FROM generate_series(1, 20) AS s(id);

-- 10. ITENS BIBLIOGRÁFICOS (200 Registos) - GERADOS - Depende de 'Editora'
INSERT INTO ItemBibliografico (titulo, isbn, ano_publicacao, id_editora, descricao)
SELECT 
    'Livro ' || s.id || ' - ' || (ARRAY[
        'A Arte da Programação', 'História de Portugal', 'Matemática Avançada', 
        'Física Moderna', 'Química Orgânica', 'Biologia Molecular', 
        'Literatura Portuguesa', 'Filosofia Contemporânea', 'Economia Global',
        'Direito Constitucional', 'Medicina Interna', 'Arquitetura Sustentável',
        'Psicologia Cognitiva', 'Sociologia Urbana', 'Engenharia de Software'
    ])[floor(random() * 15) + 1],
    '978-' || lpad((floor(random() * 90000))::text, 5, '0') || '-' || lpad((floor(random() * 100))::text, 3, '0') || '-' || lpad((floor(random() * 10))::text, 1, '0'),
    1950 + floor(random() * 74)::int,
    floor(random() * 15)::int + 1,
    'Descrição detalhada do livro ' || s.id || '. Obra fundamental na sua área de conhecimento.'
FROM generate_series(1, 200) AS s(id);

-- 11. LIVROS (200 Registos) - GERADOS - Depende de 'ItemBibliografico'
INSERT INTO Livro (id_item, numero_paginas, edicao)
SELECT 
    s.id,
    100 + floor(random() * 500)::int,
    (floor(random() * 5) + 1)::text || 'ª Edição'
FROM generate_series(1, 200) AS s(id);

-- 12. ITEM AUTOR (400 Registos) - GERADOS - Depende de 'ItemBibliografico' e 'Autor'
INSERT INTO ItemAutor (id_item, id_autor, funcao, ordem_autor)
SELECT 
    (floor(random() * 200) + 1)::int,
    (floor(random() * 50) + 1)::int,
    CASE WHEN floor(random() * 10) = 0 THEN 'Co-autor' ELSE 'Autor' END,
    (floor(random() * 3) + 1)::smallint
FROM generate_series(1, 400) AS s(id)
ON CONFLICT (id_item, id_autor) DO NOTHING;

-- 13. CÓPIAS ITEM (600 Registos) - GERADOS - Depende de 'ItemBibliografico' e 'Biblioteca'
INSERT INTO CopiaItem (id_item, id_biblioteca, codigo_barras, estado, localizacao, data_aquisicao)
SELECT 
    (floor(random() * 200) + 1)::int,
    (floor(random() * 8) + 1)::int,
    'CB' || lpad(s.id::text, 6, '0'),
    (ARRAY['Disponivel', 'Emprestado', 'Reservado', 'Em Manutencao'])[floor(random() * 4) + 1],
    'Estante ' || chr(65 + floor(random() * 26)::int) || (floor(random() * 50) + 1)::text,
    DATE '2018-01-01' + (floor(random() * 2000))::int * INTERVAL '1 day'
FROM generate_series(1, 600) AS s(id);

-- 14. EMPRÉSTIMOS (400 Registos) - GERADOS - Depende de 'Utilizador' e 'CopiaItem'
INSERT INTO Emprestimo (id_utilizador, id_copia, data_emprestimo, data_devolucao_prevista, data_devolucao_real, estado, renovacoes)
SELECT 
    (floor(random() * 200) + 1)::int,  -- Estudantes (1-200)
    (floor(random() * 600) + 1)::int,
    DATE '2023-01-01' + (floor(random() * 400))::int * INTERVAL '1 day',
    DATE '2023-01-01' + (floor(random() * 400) + 15)::int * INTERVAL '1 day',
    CASE 
        WHEN floor(random() * 10) < 7 THEN DATE '2023-01-01' + (floor(random() * 400) + 10)::int * INTERVAL '1 day'
        ELSE NULL 
    END,
    CASE 
        WHEN floor(random() * 10) < 7 THEN 'Concluido'
        WHEN floor(random() * 10) = 7 THEN 'Atrasado'
        ELSE 'Ativo'
    END,
    floor(random() * 3)::smallint
FROM generate_series(1, 400) AS s(id);

-- 15. MULTAS (100 Registos) - GERADOS - Depende de 'Emprestimo'
-- Vamos criar multas apenas para empréstimos concluídos para evitar conflitos
INSERT INTO Multa (id_emprestimo, valor, data_criacao, data_pagamento, estado, motivo)
SELECT 
    e.id_emprestimo,
    (floor(random() * 1500) + 500)::decimal(10,2) / 100,  -- Valores entre 5.00 e 20.00
    e.data_devolucao_prevista + INTERVAL '1 day',
    CASE WHEN floor(random() * 10) < 6 THEN e.data_devolucao_prevista + INTERVAL '5 days' ELSE NULL END,
    CASE WHEN floor(random() * 10) < 6 THEN 'Paga' ELSE 'Pendente' END,
    'Atraso na devolução do item'
FROM Emprestimo e
WHERE e.estado = 'Concluido' AND e.data_devolucao_real > e.data_devolucao_prevista
LIMIT 100;

-- 16. RESERVAS (150 Registos) - GERADOS - Depende de 'Utilizador' e 'ItemBibliografico'
-- Vamos usar apenas utilizadores que não têm multas pendentes
INSERT INTO Reserva (id_utilizador, id_item, data_reserva, validade, estado)
SELECT 
    u.id_utilizador,
    (floor(random() * 200) + 1)::int,
    TIMESTAMP '2024-01-01' + (floor(random() * 2000))::int * INTERVAL '1 hour',
    TIMESTAMP '2024-01-01' + (floor(random() * 2000) + 168)::int * INTERVAL '1 hour', -- +7 dias
    CASE 
        WHEN floor(random() * 10) < 5 THEN 'Ativa'
        WHEN floor(random() * 10) < 8 THEN 'Expirada'
        ELSE 'Cancelada'
    END
FROM Utilizador u
WHERE u.id_utilizador NOT IN (
    SELECT DISTINCT e.id_utilizador 
    FROM Emprestimo e 
    JOIN Multa m ON e.id_emprestimo = m.id_emprestimo 
    WHERE m.estado = 'Pendente'
)
LIMIT 150;

-- 17. AQUISIÇÕES (80 Registos) - GERADOS - Depende de 'Fornecedor' e 'ItemBibliografico'
INSERT INTO Aquisicao (id_fornecedor, id_item, data_aquisicao, quantidade, preco_unitario, total)
SELECT 
    (floor(random() * 12) + 1)::int,
    (floor(random() * 200) + 1)::int,
    DATE '2022-01-01' + (floor(random() * 800))::int * INTERVAL '1 day',
    floor(random() * 10)::int + 1,
    (floor(random() * 4000) + 1000)::decimal(10,2) / 100,  -- Preços entre 10.00 e 50.00
    ((floor(random() * 10)::int + 1) * ((floor(random() * 4000) + 1000)::decimal(10,2) / 100))::decimal(10,2)
FROM generate_series(1, 80) AS s(id);

-- VERIFICAÇÃO FINAL
SELECT 'POPULAÇÃO DE DADOS CONCLUÍDA' as mensagem;
SELECT 'TOTAIS DE REGISTOS INSERIDOS:' as info;
SELECT 
    'Editora' as tabela, COUNT(*) as total FROM Editora
    UNION ALL SELECT 'Biblioteca', COUNT(*) FROM Biblioteca
    UNION ALL SELECT 'Fornecedor', COUNT(*) FROM Fornecedor
    UNION ALL SELECT 'Autor', COUNT(*) FROM Autor
    UNION ALL SELECT 'Utilizador', COUNT(*) FROM Utilizador
    UNION ALL SELECT 'Estudante', COUNT(*) FROM Estudante
    UNION ALL SELECT 'Funcionario', COUNT(*) FROM Funcionario
    UNION ALL SELECT 'Docente', COUNT(*) FROM Docente
    UNION ALL SELECT 'FuncionarioBiblioteca', COUNT(*) FROM FuncionarioBiblioteca
    UNION ALL SELECT 'ItemBibliografico', COUNT(*) FROM ItemBibliografico
    UNION ALL SELECT 'Livro', COUNT(*) FROM Livro
    UNION ALL SELECT 'ItemAutor', COUNT(*) FROM ItemAutor
    UNION ALL SELECT 'CopiaItem', COUNT(*) FROM CopiaItem
    UNION ALL SELECT 'Emprestimo', COUNT(*) FROM Emprestimo
    UNION ALL SELECT 'Multa', COUNT(*) FROM Multa
    UNION ALL SELECT 'Reserva', COUNT(*) FROM Reserva
    UNION ALL SELECT 'Aquisicao', COUNT(*) FROM Aquisicao
ORDER BY tabela;

SELECT '📊 TOTAL GERAL: ' || (
    (SELECT COUNT(*) FROM Editora) +
    (SELECT COUNT(*) FROM Biblioteca) +
    (SELECT COUNT(*) FROM Fornecedor) +
    (SELECT COUNT(*) FROM Autor) +
    (SELECT COUNT(*) FROM Utilizador) +
    (SELECT COUNT(*) FROM Estudante) +
    (SELECT COUNT(*) FROM Funcionario) +
    (SELECT COUNT(*) FROM Docente) +
    (SELECT COUNT(*) FROM FuncionarioBiblioteca) +
    (SELECT COUNT(*) FROM ItemBibliografico) +
    (SELECT COUNT(*) FROM Livro) +
    (SELECT COUNT(*) FROM ItemAutor) +
    (SELECT COUNT(*) FROM CopiaItem) +
    (SELECT COUNT(*) FROM Emprestimo) +
    (SELECT COUNT(*) FROM Multa) +
    (SELECT COUNT(*) FROM Reserva) +
    (SELECT COUNT(*) FROM Aquisicao)
) || ' registos inseridos' as resumo;