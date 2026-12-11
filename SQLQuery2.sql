create database BibliotecaDC;
use BibliotecaDC;


-- criacao de todas as tabelas
create table Livro
(
	ISBN varchar(20) primary key,
	titulo varchar(100) not null,
	editora varchar(100) null,
	anoPublicacao int null,
	qtdDisponivel int not null default 0
);

create table Usuario
(
	idUsuario int identity(1,1) primary key,
	nomeCompleto varchar(100) not null,
	telefone varchar(20) null,
	email varchar(100) not null,
	dataCadastro date not null default getdate(),

	constraint uq_email unique (email)
);

create table Emprestimo
(
	idEmprestimo int identity(1,1) primary key,
	idUsuario int not null, 
	ISBN varchar(20) not null,
	dataEmprestimo date not null default getdate(),
	previsaoDevolucao date not null,
	dataRealDevolucao date null default null,
	situacao varchar(10) not null, --deixei situacao no lugar de status pq status é palavra reservada

	constraint fk_id_usuario foreign key (idUsuario) references Usuario(idUsuario),
	constraint fk_ISBN_livro foreign key (ISBN) references Livro(ISBN)
);

create table Autor
(
	idAutor int identity(1,1) primary key,
	nomeAutor varchar(100) not null
);

create table LivroAutor
(
	ISBN varchar(20),
	idAutor int,

	constraint pk_LivroAutor primary key (ISBN, idAutor),
	constraint fk_LivroAutor_Livro foreign key (ISBN) references Livro(ISBN),
	constraint fk_LivroAutor_Autor foreign key (idAutor) references Autor(idAutor)
);


-- inserts manuais para abastecer as tabelas (gerei os dados na IA e fiz os inserts manualmente)
insert into Autor (nomeAutor)
values
('Machado de Assis'),
('Clarice Lispector'),
('J. K. Rowling'),
('George Orwell'),
('J. R. R. Tolkien'),
('Stephen King'),
('Agatha Christie'),
('Paulo Coelho'),
('José Saramago'),
('Mary Shelley');

insert into Livro (ISBN, titulo, editora, anoPublicacao, qtdDisponivel)
values
('9788535914849', 'Dom Casmurro', 'Companhia das Letras', 1899, 5),
('9788532508692', 'A Hora da Estrela', 'Rocco', 1977, 3),
('9788532530793', 'Harry Potter e a Pedra Filosofal', 'Rocco', 1997, 8),
('9788535914840', '1984', 'Companhia das Letras', 1949, 4),
('9788533613379', 'O Senhor dos Anéis', 'Martins Fontes', 1954, 6),
('9788556510781', 'It: A Coisa', 'Suma', 1986, 2),
('9788525432599', 'Assassinato no Expresso do Oriente', 'L&PM', 1934, 5),
('9788576653721', 'O Alquimista', 'Paralela', 1988, 7),
('9788539004110', 'Ensaio sobre a Cegueira', 'Companhia das Letras', 1995, 3),
('9788535909557', 'Frankenstein', 'Penguin Companhia', 1818, 4);

insert into Usuario (nomeCompleto, telefone, email)
values
('Ana Beatriz Silva', '11987654321', 'ana.silva@faculdade.edu.br'),
('João Pedro Santos', '11976543210', 'joao.santos@faculdade.edu.br'),
('Mariana Oliveira Costa', NULL, 'mariana.costa@faculdade.edu.br'),
('Lucas Gabriel Souza', '11999887766', 'lucas.souza@faculdade.edu.br'),
('Camila Rodrigues Lima', '11988776655', 'camila.lima@faculdade.edu.br'),
('Rafael Almeida Ferreira', NULL, 'rafael.ferreira@faculdade.edu.br'),
('Beatriz Martins Rocha', '11977665544', 'beatriz.rocha@faculdade.edu.br'),
('Pedro Henrique Gomes', '11966554433', 'pedro.gomes@faculdade.edu.br'),
('Isabela Fernandes Melo', NULL, 'isabela.melo@faculdade.edu.br'),
('Gabriel Costa Ribeiro', '11955443322', 'gabriel.ribeiro@faculdade.edu.br');

insert into LivroAutor (ISBN, idAutor)
values
('9788535914849', 1),
('9788532508692', 2),
('9788532530793', 3),
('9788535914840', 4),
('9788533613379', 5),
('9788556510781', 6),
('9788525432599', 7),
('9788576653721', 8),
('9788539004110', 9),
('9788535909557', 10);


-- consulta dos registros realizados acima
SELECT
    L.ISBN,
    L.titulo,
    A.nomeAutor
FROM Livro L
INNER JOIN LivroAutor LA
    ON L.ISBN = LA.ISBN
INNER JOIN Autor A
    ON LA.idAutor = A.idAutor;
