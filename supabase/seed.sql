-- Dados de exemplo para testar a lista e os filtros.
-- Rode DEPOIS do schema.sql (SQL Editor > New query > Run).
-- Rodando pelo SQL Editor, criado_por_email fica vazio (não há usuário logado).

insert into public.treinos (nome, grupo_muscular, dia_semana, duracao_minutos, observacoes)
values
  ('Treino A - Peito e tríceps', 'peito',         1, 60, 'Supino reto, supino inclinado, crucifixo, tríceps corda'),
  ('Treino B - Costas e bíceps', 'costas',        2, 60, 'Puxada frontal, remada curvada, rosca direta'),
  ('Treino C - Pernas',          'pernas',        3, 75, 'Agachamento, leg press, cadeira extensora, stiff'),
  ('Ombros e abdômen',           'ombros',        4, 50, 'Desenvolvimento, elevação lateral, prancha'),
  ('Cardio leve',                'cardio',        5, 40, 'Esteira 30 min + bicicleta 10 min'),
  ('Glúteos',                    'gluteos',       6, 45, 'Elevação pélvica, abdução, afundo'),
  ('Full body de domingo',       'corpo_inteiro', 7, 90, null);
