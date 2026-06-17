CREATE TYPE status_consulta AS ENUM ('agendada', 'realizada', 'cancelada');

CREATE TABLE especialidade (
    id_especialidade INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE paciente (
    cpf VARCHAR(11) PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    data_nascimento DATE NOT NULL,
    telefone VARCHAR(15),
    email VARCHAR(100),
    endereco VARCHAR(255)
);

CREATE TABLE medico (
    cpf VARCHAR(11) PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    id_especialidade INT NOT NULL,
    telefone VARCHAR(15),
    email VARCHAR(100),
    FOREIGN KEY (id_especialidade) REFERENCES especialidade(id_especialidade)
);

CREATE TABLE consulta (
    id_consulta INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cpf_paciente VARCHAR(11) NOT NULL,
    cpf_medico VARCHAR(11) NOT NULL,
    data_consulta DATE NOT NULL,
    horario TIME NOT NULL,
    status status_consulta DEFAULT 'agendada',
    FOREIGN KEY (cpf_paciente) REFERENCES paciente(cpf),
    FOREIGN KEY (cpf_medico) REFERENCES medico(cpf),
    CONSTRAINT uk_medico_data_hora UNIQUE (cpf_medico, data_consulta, horario),
    CONSTRAINT uk_paciente_data_hora UNIQUE (cpf_paciente, data_consulta, horario)
);

CREATE TABLE exame (
    id_exame INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome_exame VARCHAR(100) NOT NULL,
    descricao TEXT
);

CREATE TABLE consulta_exame (
    id_consulta INT NOT NULL,
    id_exame INT NOT NULL,
    PRIMARY KEY (id_consulta, id_exame),
    FOREIGN KEY (id_consulta) REFERENCES consulta(id_consulta) ON DELETE CASCADE,
    FOREIGN KEY (id_exame) REFERENCES exame(id_exame) ON DELETE CASCADE
);

CREATE OR REPLACE FUNCTION valida_data_agendamento()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.data_consulta < CURRENT_DATE THEN
        RAISE EXCEPTION 'Violação de Regra de Negócio: Não é permitido agendar consultas em datas passadas.';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_valida_data_agendamento
BEFORE INSERT ON consulta
FOR EACH ROW EXECUTE FUNCTION valida_data_agendamento();

INSERT INTO especialidade (nome) VALUES 
('Cardiologia'), ('Dermatologia'), ('Ortopedia'), ('Pediatria'), ('Neurologia');

INSERT INTO paciente (cpf, nome, data_nascimento, telefone, email, endereco) VALUES 
('11111111111', 'Ana Silva', '1985-04-12', '11999998888', 'ana@email.com', 'Rua A, 123'),
('22222222222', 'Carlos Mendes', '1990-08-25', '11988887777', 'carlos@email.com', 'Rua B, 456'),
('33333333333', 'Beatriz Souza', '1978-11-03', '11977776666', 'beatriz@email.com', 'Av Central, 789'),
('44444444444', 'Fernando Costa', '2001-02-15', '11966665555', 'fernando@email.com', 'Praça X, 321'),
('55555555555', 'Mariana Rocha', '1995-07-30', '11955554444', 'mariana@email.com', 'Rua Y, 987');

INSERT INTO medico (cpf, nome, id_especialidade, telefone, email) VALUES 
('66666666666', 'Dr. Roberto Alves', 1, '11911112222', 'roberto.cardio@clinica.com'),
('77777777777', 'Dra. Fernanda Lima', 2, '11922223333', 'fernanda.dermato@clinica.com'),
('88888888888', 'Dr. João Pedro', 3, '11933334444', 'joao.orto@clinica.com'),
('99999999999', 'Dra. Camila Nunes', 4, '11944445555', 'camila.ped@clinica.com'),
('00000000000', 'Dr. Lucas Martins', 5, '11955556666', 'lucas.neuro@clinica.com');

INSERT INTO consulta (cpf_paciente, cpf_medico, data_consulta, horario, status) VALUES 
('11111111111', '66666666666', '2026-07-10', '09:00:00', 'agendada'),
('22222222222', '66666666666', '2026-07-10', '10:00:00', 'agendada'),
('33333333333', '77777777777', '2026-07-11', '14:00:00', 'agendada'),
('11111111111', '88888888888', '2026-07-12', '11:00:00', 'agendada'),
('44444444444', '00000000000', '2026-07-15', '08:30:00', 'agendada');

INSERT INTO exame (nome_exame, descricao) VALUES 
('Eletrocardiograma', 'Exame para avaliar o ritmo elétrico do coração.'),
('Hemograma Completo', 'Exame de sangue para avaliação geral de saúde.'),
('Raio-X de Tórax', 'Radiografia médica da região torácica.'),
('Eletroencefalograma', 'Exame para avaliar a atividade elétrica cerebral.'),
('Ultrassom Abdominal', 'Avaliação por imagem dos órgãos abdominais.');

INSERT INTO consulta_exame (id_consulta, id_exame) VALUES 
(1, 1), 
(1, 2), 
(3, 2), 
(4, 3), 
(5, 4);

SELECT c.id_consulta, m.nome AS medico, c.data_consulta, c.horario, c.status
FROM consulta c
JOIN medico m ON c.cpf_medico = m.cpf
WHERE c.cpf_paciente = '11111111111';

SELECT m.nome AS medico, e.nome AS especialidade
FROM medico m
JOIN especialidade e ON m.id_especialidade = e.id_especialidade
ORDER BY e.nome, m.nome;

SELECT m.nome AS medico, COUNT(c.id_consulta) AS total_consultas
FROM medico m
LEFT JOIN consulta c ON m.cpf = c.cpf_medico
GROUP BY m.nome
ORDER BY total_consultas DESC;

SELECT p.nome, p.cpf
FROM paciente p
LEFT JOIN consulta c ON p.cpf = c.cpf_paciente
WHERE c.id_consulta IS NULL;

SELECT id_consulta, data_consulta, horario, status
FROM consulta
WHERE data_consulta BETWEEN '2026-07-10' AND '2026-07-12'
ORDER BY data_consulta, horario;

SELECT 
    p.nome AS paciente, 
    m.nome AS medico, 
    e.nome AS especialidade, 
    c.data_consulta, 
    c.horario
FROM consulta c
JOIN paciente p ON c.cpf_paciente = p.cpf
JOIN medico m ON c.cpf_medico = m.cpf
JOIN especialidade e ON m.id_especialidade = e.id_especialidade;
