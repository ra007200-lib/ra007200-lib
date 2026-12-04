
-- TRABALHO PRATICO 04 - TRIGGER E LOG
-- Banco de dados: biblioteca_db

-- Tabela para armazenar o historico de alteracoes
CREATE TABLE log_emprestimos (
    log_id SERIAL PRIMARY KEY,
    emprestimo_id INT,
    operacao VARCHAR(20),
    status_anterior VARCHAR(30),
    status_novo VARCHAR(30),
    data_alteracao TIMESTAMP DEFAULT NOW()
);

-- Funcao para registrar as alteracoes dos emprestimos
CREATE OR REPLACE FUNCTION fn_log_emprestimos()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO log_emprestimos (
        emprestimo_id,
        operacao,
        status_anterior,
        status_novo
    )
    VALUES (
        OLD.emprestimo_id,
        'UPDATE',
        OLD.emprestimo_status,
        NEW.emprestimo_status
    );

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para registrar alteracoes no status
CREATE TRIGGER trg_log_emprestimos
AFTER UPDATE OF emprestimo_status
ON emprestimos
FOR EACH ROW
WHEN (OLD.emprestimo_status IS DISTINCT FROM NEW.emprestimo_status)
EXECUTE FUNCTION fn_log_emprestimos();
