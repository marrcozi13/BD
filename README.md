# Sistema de Gestão de Biblioteca Universitária

## Descrição do Projeto
Sistema completo de gestão para bibliotecas universitárias desenvolvido em PostgreSQL para a Universidade de Lisboa. Inclui gestão de utilizadores, acervo bibliográfico, empréstimos, reservas e sistema financeiro.

## Pré-requisitos

- **PostgreSQL** (versão 12 ou superior)
- **Acesso** a uma base de dados PostgreSQL
- **Permissões** para criar tabelas e executar scripts SQL

## Instalação Rápida

### 1. Criar Base de Dados
sql
CREATE DATABASE biblioteca_universitaria;
\c biblioteca_universitaria;

# 1. Schema da base de dados
psql -d biblioteca_universitaria -f schema.sql

# 2. Dados de exemplo (2.000+ registos)
psql -d biblioteca_universitaria -f data.sql

# 3. Consultas analíticas (opcional)
psql -d biblioteca_universitaria -f queries.sql

## Estrutura dos Ficheiros
                  Conteúdos                Descrição
schema.sql | 19 tabelas + 3 triggers |	Estrutura completa da BD
data.sql | 2.000+ registos reais | Dados da ULisboa
queries.sql |	20 consultas analíticas |	Relatórios e estatísticas

## Verificar Tabelas Criadas
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;

## Verificar Dados Carregados
SELECT 'Utilizadores' as tabela, COUNT(*) as total FROM Utilizador
UNION ALL SELECT 'Itens Bibliográficos', COUNT(*) FROM ItemBibliografico
UNION ALL SELECT 'Empréstimos', COUNT(*) FROM Emprestimo
UNION ALL SELECT 'Cópias', COUNT(*) FROM CopiaItem;

## Testar Trigger
SELECT trigger_name, event_manipulation, event_object_table
FROM information_schema.triggers 
WHERE trigger_schema = 'public';

## Estrutura do Sistema

# Entidades Principais
Utilizadores: 200 Estudantes, 100 Funcionários (30 Docentes, 20 Biblioteca)
Itens: Livros, Periódicos, Recursos Digitais
Bibliotecas: 8 bibliotecas da ULisboa
Operações: Empréstimos, Reservas, Multas, Aquisições

# Triggers Automáticos
Atualização estado cópias - Quando empréstimo é criado/concluído
Multas automáticas - Por atrasos na devolução
Validação reservas - Bloqueia com multas pendentes

## Consultas Incluídas

-Principais Relatórios em queries.sql
-Top 10 livros mais emprestados
-Estatísticas por curso/área
-Multas pendentes e valores
-Livros disponíveis por biblioteca
-Empréstimos ativos e atrasados

## Resolução de Problemas

(Erro: "Permissão negada")
# Conceder permissões ao utilizador
sudo -u postgres psql -c "ALTER USER seu_usuario CREATEDB;"
-Eficiência do sistema

(Erro: "Base de dados não existe")
# Listar bases de dados existentes
psql -l

# Criar base de dados
createdb biblioteca_universitaria

(Recriar Tudo)
# Recriar completamente
psql -d postgres -c "DROP DATABASE IF EXISTS biblioteca_universitaria;"
psql -d postgres -c "CREATE DATABASE biblioteca_universitaria;"
psql -d biblioteca_universitaria -f schema.sql
psql -d biblioteca_universitaria -f data.sql

(Verificar Dependências)
-- Verificar se há registos órfãos
SELECT 'Emprestimos sem utilizador' as problema, COUNT(*) 
FROM Emprestimo WHERE id_utilizador NOT IN (SELECT id_utilizador FROM Utilizador)
UNION ALL
SELECT 'Cópias sem item', COUNT(*) 
FROM CopiaItem WHERE id_item NOT IN (SELECT id_item FROM ItemBibliografico);

## Utilização Básica

# Consultas Rápidas
-- Empréstimos ativos
SELECT * FROM Emprestimo WHERE estado = 'Ativo';
-- Multas pendentes
SELECT * FROM Multa WHERE estado = 'Pendente';
-- Livros disponíveis
SELECT * FROM CopiaItem WHERE estado = 'Disponivel';

# Executar Todas as Análises
\i queries.sql


GRUPO 63 - SISTEMA DE BIBLIOTECA UNIVERSITÁRIA
UNIVERSIDADE DE LISBOA
