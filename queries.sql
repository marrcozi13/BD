
-- =============================================
-- queries.sql - 20 INTERROGAÇÕES SQL
-- Funcionalidades Principais do Sistema
-- =============================================

-- 1. LISTAGEM DE LIVROS DISPONÍVEIS POR BIBLIOTECA
SELECT 
    b.nome as biblioteca,
    ib.titulo,
    ib.isbn,
    e.nome as editora,
    COUNT(ci.id_copia) as copias_disponiveis
FROM CopiaItem ci
JOIN ItemBibliografico ib ON ci.id_item = ib.id_item
JOIN Biblioteca b ON ci.id_biblioteca = b.id_biblioteca
JOIN Editora e ON ib.id_editora = e.id_editora
WHERE ci.estado = 'Disponivel'
GROUP BY b.nome, ib.titulo, ib.isbn, e.nome
ORDER BY b.nome, copias_disponiveis DESC;

-- 2. EMPRÉSTIMOS ATIVOS COM DETALHES COMPLETOS
SELECT 
    u.nome_completo as utilizador,
    e.numero_estudante,
    ib.titulo,
    b.nome as biblioteca,
    emp.data_emprestimo,
    emp.data_devolucao_prevista,
    (emp.data_devolucao_prevista - CURRENT_DATE) as dias_restantes
FROM Emprestimo emp
JOIN Utilizador u ON emp.id_utilizador = u.id_utilizador
JOIN Estudante e ON u.id_utilizador = e.id_utilizador
JOIN CopiaItem ci ON emp.id_copia = ci.id_copia
JOIN ItemBibliografico ib ON ci.id_item = ib.id_item
JOIN Biblioteca b ON ci.id_biblioteca = b.id_biblioteca
WHERE emp.estado = 'Ativo'
ORDER BY dias_restantes ASC;

-- 3. TOP 10 LIVROS MAIS EMPRESTADOS
SELECT 
    ib.titulo,
    e.nome as editora,
    COUNT(emp.id_emprestimo) as total_emprestimos,
    COUNT(DISTINCT emp.id_utilizador) as utilizadores_unicos
FROM Emprestimo emp
JOIN CopiaItem ci ON emp.id_copia = ci.id_copia
JOIN ItemBibliografico ib ON ci.id_item = ib.id_item
JOIN Editora e ON ib.id_editora = e.id_editora
GROUP BY ib.titulo, e.nome
ORDER BY total_emprestimos DESC
LIMIT 10;

-- 4. UTILIZADORES COM MULTAS PENDENTES
SELECT 
    u.nome_completo,
    u.email,
    e.numero_estudante,
    e.curso,
    COUNT(m.id_multa) as multas_pendentes,
    SUM(m.valor) as total_devido
FROM Utilizador u
JOIN Estudante e ON u.id_utilizador = e.id_utilizador
JOIN Emprestimo emp ON u.id_utilizador = emp.id_utilizador
JOIN Multa m ON emp.id_emprestimo = m.id_emprestimo
WHERE m.estado = 'Pendente'
GROUP BY u.nome_completo, u.email, e.numero_estudante, e.curso
HAVING COUNT(m.id_multa) > 0
ORDER BY total_devido DESC;

-- 5. RESERVAS ATIVAS POR ITEM
SELECT 
    ib.titulo,
    COUNT(r.id_reserva) as reservas_ativas,
    MIN(r.data_reserva) as reserva_mais_antiga,
    MAX(r.validade) as proxima_expiracao
FROM Reserva r
JOIN ItemBibliografico ib ON r.id_item = ib.id_item
WHERE r.estado = 'Ativa'
GROUP BY ib.titulo, ib.id_item
HAVING COUNT(r.id_reserva) > 0
ORDER BY reservas_ativas DESC;

-- 6. ESTATÍSTICAS DE USO POR CURSO
SELECT 
    e.curso,
    COUNT(DISTINCT emp.id_utilizador) as estudantes_ativos,
    COUNT(emp.id_emprestimo) as total_emprestimos,
    ROUND(AVG(l.numero_paginas), 0) as media_paginas_emprestadas
FROM Emprestimo emp
JOIN Estudante e ON emp.id_utilizador = e.id_utilizador
JOIN CopiaItem ci ON emp.id_copia = ci.id_copia
JOIN Livro l ON ci.id_item = l.id_item
GROUP BY e.curso
ORDER BY total_emprestimos DESC;

-- 7. AQUISIÇÕES POR EDITORA NO ÚLTIMO ANO
SELECT 
    e.nome as editora,
    COUNT(a.id_aquisicao) as total_aquisicoes,
    SUM(a.quantidade) as total_exemplares,
    SUM(a.total) as valor_total,
    ROUND(AVG(a.preco_unitario), 2) as preco_medio
FROM Aquisicao a
JOIN ItemBibliografico ib ON a.id_item = ib.id_item
JOIN Editora e ON ib.id_editora = e.id_editora
WHERE a.data_aquisicao >= CURRENT_DATE - INTERVAL '1 year'
GROUP BY e.nome
ORDER BY valor_total DESC;

-- 8. EMPRÉSTIMOS ATRASADOS COM DETALHES
SELECT 
    u.nome_completo,
    u.email,
    ib.titulo,
    emp.data_emprestimo,
    emp.data_devolucao_prevista,
    (CURRENT_DATE - emp.data_devolucao_prevista) as dias_atraso,
    m.valor as multa
FROM Emprestimo emp
JOIN Utilizador u ON emp.id_utilizador = u.id_utilizador
JOIN CopiaItem ci ON emp.id_copia = ci.id_copia
JOIN ItemBibliografico ib ON ci.id_item = ib.id_item
LEFT JOIN Multa m ON emp.id_emprestimo = m.id_emprestimo AND m.estado = 'Pendente'
WHERE emp.estado = 'Atrasado'
ORDER BY dias_atraso DESC;

-- 9. AUTORES MAIS POPULARES (POR EMPRÉSTIMOS)
SELECT 
    a.nome_completo as autor,
    a.nacionalidade,
    COUNT(emp.id_emprestimo) as total_emprestimos
FROM Autor a
JOIN ItemAutor ia ON a.id_autor = ia.id_autor
JOIN ItemBibliografico ib ON ia.id_item = ib.id_item
JOIN CopiaItem ci ON ib.id_item = ci.id_item
JOIN Emprestimo emp ON ci.id_copia = emp.id_copia
GROUP BY a.nome_completo, a.nacionalidade
ORDER BY total_emprestimos DESC
LIMIT 15;

-- 10. DISTRIBUIÇÃO DE ESTADO DAS CÓPIAS POR BIBLIOTECA
SELECT 
    b.nome as biblioteca,
    ci.estado,
    COUNT(ci.id_copia) as total_copias,
    ROUND(COUNT(ci.id_copia) * 100.0 / SUM(COUNT(ci.id_copia)) OVER (PARTITION BY b.nome), 2) as percentagem
FROM CopiaItem ci
JOIN Biblioteca b ON ci.id_biblioteca = b.id_biblioteca
GROUP BY b.nome, ci.estado
ORDER BY b.nome, total_copias DESC;

-- 11. HISTÓRICO DE EMPRÉSTIMOS POR MÊS
SELECT 
    EXTRACT(YEAR FROM data_emprestimo) as ano,
    EXTRACT(MONTH FROM data_emprestimo) as mes,
    TO_CHAR(data_emprestimo, 'Month') as nome_mes,
    COUNT(id_emprestimo) as total_emprestimos,
    COUNT(DISTINCT id_utilizador) as utilizadores_unicos
FROM Emprestimo
GROUP BY ano, mes, nome_mes
ORDER BY ano DESC, mes DESC;

-- 12. ITENS MAIS RESERVADOS NUNCA EMPRESTADOS
SELECT 
    ib.titulo,
    COUNT(r.id_reserva) as total_reservas,
    COUNT(emp.id_emprestimo) as total_emprestimos
FROM ItemBibliografico ib
JOIN Reserva r ON ib.id_item = r.id_item
LEFT JOIN CopiaItem ci ON ib.id_item = ci.id_item
LEFT JOIN Emprestimo emp ON ci.id_copia = emp.id_copia
GROUP BY ib.titulo, ib.id_item
HAVING COUNT(emp.id_emprestimo) = 0 AND COUNT(r.id_reserva) > 0
ORDER BY total_reservas DESC;

-- 13. RENOVAÇÕES POR UTILIZADOR
SELECT 
    u.nome_completo,
    e.curso,
    COUNT(emp.id_emprestimo) as total_emprestimos,
    SUM(emp.renovacoes) as total_renovacoes,
    ROUND(AVG(emp.renovacoes), 2) as media_renovacoes
FROM Emprestimo emp
JOIN Utilizador u ON emp.id_utilizador = u.id_utilizador
JOIN Estudante e ON u.id_utilizador = e.id_utilizador
GROUP BY u.nome_completo, e.curso
HAVING SUM(emp.renovacoes) > 0
ORDER BY total_renovacoes DESC;

-- 14. FORNECEDORES MAIS UTILIZADOS
SELECT 
    f.nome as fornecedor,
    COUNT(a.id_aquisicao) as total_compras,
    SUM(a.quantidade) as total_exemplares,
    SUM(a.total) as valor_total_gasto,
    ROUND(AVG(a.preco_unitario), 2) as preco_medio
FROM Aquisicao a
JOIN Fornecedor f ON a.id_fornecedor = f.id_fornecedor
GROUP BY f.nome
ORDER BY valor_total_gasto DESC;

-- 15. EMPRÉSTIMOS POR IDADE DO LIVRO
SELECT 
    CASE 
        WHEN (EXTRACT(YEAR FROM CURRENT_DATE) - ib.ano_publicacao) < 5 THEN '0-5 anos'
        WHEN (EXTRACT(YEAR FROM CURRENT_DATE) - ib.ano_publicacao) BETWEEN 5 AND 10 THEN '5-10 anos'
        WHEN (EXTRACT(YEAR FROM CURRENT_DATE) - ib.ano_publicacao) BETWEEN 11 AND 20 THEN '11-20 anos'
        ELSE 'Mais de 20 anos'
    END as idade_livro,
    COUNT(emp.id_emprestimo) as total_emprestimos,
    ROUND(AVG(l.numero_paginas), 0) as media_paginas
FROM Emprestimo emp
JOIN CopiaItem ci ON emp.id_copia = ci.id_copia
JOIN ItemBibliografico ib ON ci.id_item = ib.id_item
JOIN Livro l ON ib.id_item = l.id_item
GROUP BY idade_livro
ORDER BY total_emprestimos DESC;

-- 16. TAXA DE DEVOLUÇÃO POR BIBLIOTECA
SELECT 
    b.nome as biblioteca,
    COUNT(emp.id_emprestimo) as total_emprestimos,
    COUNT(CASE WHEN emp.estado = 'Concluido' THEN 1 END) as devolucoes_concluidas,
    COUNT(CASE WHEN emp.estado = 'Atrasado' THEN 1 END) as emprestimos_atrasados,
    ROUND(COUNT(CASE WHEN emp.estado = 'Concluido' THEN 1 END) * 100.0 / COUNT(emp.id_emprestimo), 2) as taxa_devolucao
FROM Emprestimo emp
JOIN CopiaItem ci ON emp.id_copia = ci.id_copia
JOIN Biblioteca b ON ci.id_biblioteca = b.id_biblioteca
GROUP BY b.nome
ORDER BY taxa_devolucao DESC;

-- 17. UTILIZADORES MAIS ATIVOS (TOP 15)
SELECT 
    u.nome_completo,
    e.curso,
    e.ano_matricula,
    COUNT(emp.id_emprestimo) as total_emprestimos,
    COUNT(r.id_reserva) as total_reservas,
    COUNT(emp.id_emprestimo) + COUNT(r.id_reserva) as atividade_total
FROM Utilizador u
JOIN Estudante e ON u.id_utilizador = e.id_utilizador
LEFT JOIN Emprestimo emp ON u.id_utilizador = emp.id_utilizador
LEFT JOIN Reserva r ON u.id_utilizador = r.id_utilizador
GROUP BY u.nome_completo, e.curso, e.ano_matricula
ORDER BY atividade_total DESC
LIMIT 15;

-- 18. LIVROS POR ÁREA DE CONHECIMENTO (INFERIDA DO TÍTULO)
SELECT 
    CASE 
        WHEN ib.titulo ILIKE '%programação%' OR ib.titulo ILIKE '%software%' OR ib.titulo ILIKE '%informática%' THEN 'Tecnologia'
        WHEN ib.titulo ILIKE '%medicina%' OR ib.titulo ILIKE '%saúde%' OR ib.titulo ILIKE '%enfermagem%' THEN 'Saúde'
        WHEN ib.titulo ILIKE '%direito%' OR ib.titulo ILIKE '%lei%' OR ib.titulo ILIKE '%jurídico%' THEN 'Direito'
        WHEN ib.titulo ILIKE '%economia%' OR ib.titulo ILIKE '%gestão%' OR ib.titulo ILIKE '%finanças%' THEN 'Economia'
        WHEN ib.titulo ILIKE '%psicologia%' OR ib.titulo ILIKE '%mente%' OR ib.titulo ILIKE '%comportamento%' THEN 'Psicologia'
        ELSE 'Outras'
    END as area_conhecimento,
    COUNT(ib.id_item) as total_livros,
    COUNT(emp.id_emprestimo) as total_emprestimos
FROM ItemBibliografico ib
LEFT JOIN CopiaItem ci ON ib.id_item = ci.id_item
LEFT JOIN Emprestimo emp ON ci.id_copia = emp.id_copia
GROUP BY area_conhecimento
ORDER BY total_emprestimos DESC;

-- 19. COMPARAÇÃO ENTRE DOCENTES E ESTUDANTES
SELECT 
    'Estudante' as tipo_utilizador,
    COUNT(DISTINCT emp.id_utilizador) as utilizadores_ativos,
    COUNT(emp.id_emprestimo) as total_emprestimos,
    ROUND(AVG(emp.renovacoes), 2) as media_renovacoes
FROM Emprestimo emp
JOIN Estudante e ON emp.id_utilizador = e.id_utilizador

UNION ALL

SELECT 
    'Docente' as tipo_utilizador,
    COUNT(DISTINCT emp.id_utilizador) as utilizadores_ativos,
    COUNT(emp.id_emprestimo) as total_emprestimos,
    ROUND(AVG(emp.renovacoes), 2) as media_renovacoes
FROM Emprestimo emp
JOIN Docente d ON emp.id_utilizador = d.id_utilizador;

-- 20. EFICIÊNCIA DO SISTEMA - RESUMO GERAL
SELECT 
    (SELECT COUNT(*) FROM Utilizador WHERE estado = 'Ativo') as utilizadores_ativos,
    (SELECT COUNT(*) FROM Emprestimo WHERE estado = 'Ativo') as emprestimos_ativos,
    (SELECT COUNT(*) FROM Reserva WHERE estado = 'Ativa') as reservas_ativas,
    (SELECT COUNT(*) FROM Multa WHERE estado = 'Pendente') as multas_pendentes,
    (SELECT COUNT(*) FROM CopiaItem WHERE estado = 'Disponivel') as copias_disponiveis,
    ROUND((SELECT COUNT(*) FROM Emprestimo WHERE estado = 'Concluido') * 100.0 / 
          NULLIF((SELECT COUNT(*) FROM Emprestimo), 0), 2) as taxa_sucesso_emprestimos;