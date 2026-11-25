// Respostas reduzidas da API wger, copiadas de chamadas reais (25/11/2026),
// para testar sem internet.

const categoriasJson = '''
{"count":2,"next":null,"previous":null,"results":[
  {"id":11,"name":"Chest"},{"id":9,"name":"Legs"}]}
''';

const exerciciosJson = '''
{"count":2,"next":null,"previous":null,"results":[
  {"id":73,
   "category":{"id":11,"name":"Chest"},
   "muscles":[{"id":4,"name":"Pectoralis major","name_en":"Chest","is_front":true}],
   "equipment":[{"id":1,"name":"Barbell"},{"id":8,"name":"Bench"}],
   "images":[{"id":1,"image":"https://wger.de/media/exercise-images/192/Bench-press-1.png","is_main":true}],
   "translations":[
     {"id":1,"name":"Bankdrücken","language":1,"description":"<p>...</p>"},
     {"id":2,"name":"Bench Press","language":2,"description":"<p>Lie on the bench.</p>"},
     {"id":3,"name":"Supino reto","language":7,"description":"<p>Deite no banco&nbsp;e <b>empurre</b>.</p>"}]},
  {"id":12,
   "category":{"id":9,"name":"Legs"},
   "muscles":[],"equipment":[],"images":[],
   "translations":[{"id":4,"name":"Seated Hip Adduction","language":2,"description":""}]},
  {"id":99,"category":{"id":9,"name":"Legs"},"muscles":[],"equipment":[],"images":[],
   "translations":[]}
]}
''';

const vazioJson = '{"count":0,"next":null,"previous":null,"results":[]}';
