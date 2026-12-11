Sistema de gerenciamento de biblioteca 5by5

* livros

  * identificador único do livro (isbn);
  * título;
  * editora (null);
  * ano de publicação (null);
  * quantidade disponível (controlar retirada e devolução).
* usuários

  * identificador único;
  * nome completo;
  * email institucional;
  * telefone (null);
  * data de cadastro na biblioteca (pegar do sistema no momento do cadastro).
* empréstimos

  * código do empréstimo (único);
  * data do empréstimo (pega no sistema);
  * data da previsão de devolução (uma semana depois do empréstimo);
  * data real da devolução (preenchida na devolução);
  * status do empréstimo (ativo, devolvido, atrasado).
* regras do negocio

  * um livro pode ter um ou mais autores;
  * um autor pode ter varios livros;
  * um usuario pode realizar varios emprestimos;
  * cada emprestimo é realizado por apenas um usuario;
  * cada emprestimo refere-se a um livro por vez;
  * um livro pode ser emprestado varias vezes, em momentos diferentes;
  * a data da devolução real é opcional, só será preenchida após a devolução efetiva;
  * telefone do aluno e nacionalidade do autor sao opcionais;
  * editora e ano de publicação são opcionais;
  * se o usuario tiver emprestimo atrasado, nao pode pegar outro livro.
* implementação fisica

  * montar MER e modelo relacional;
  * criação do banco de dados;
  * criar as procedures para manipular os dados;
  * inserir dados de teste e consultar para verificar se está tudo correto.



