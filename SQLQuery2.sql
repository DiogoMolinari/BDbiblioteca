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
	constraint dominio_email check (email like '%5by5.com.br');
);

-- teste da checagem de domínio
insert into Usuario(email)
values('diogo@gmail.com');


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
-- usuarios criados de forma ficticia para nao ter vazamento de dados corporativos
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
('Ana Beatriz Silva', '11987654321', 'ana.silva@@5by5.com.br'),
('João Pedro Santos', '11976543210', 'joao.santos@@5by5.com.br'),
('Mariana Oliveira Costa', NULL, 'mariana.costa@@5by5.com.br'),
('Lucas Gabriel Souza', '11999887766', 'lucas.souza@@5by5.com.br'),
('Camila Rodrigues Lima', '11988776655', 'camila.lima@@5by5.com.br'),
('Rafael Almeida Ferreira', NULL, 'rafael.ferreira@@5by5.com.br'),
('Beatriz Martins Rocha', '11977665544', 'beatriz.rocha@@5by5.com.br'),
('Pedro Henrique Gomes', '11966554433', 'pedro.gomes@@5by5.com.br'),
('Isabela Fernandes Melo', NULL, 'isabela.melo@@5by5.com.br'),
('Gabriel Costa Ribeiro', '11955443322', 'gabriel.ribeiro@@5by5.com.br');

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
select
    L.ISBN,
    L.titulo,
    A.nomeAutor
from Livro L
inner join LivroAutor LA
    on L.ISBN = LA.ISBN
inner join Autor A
    on LA.idAutor = A.idAutor;



-- criacao da procedure de emprestimo
create procedure EmprestarLivro
	@idUsuario int, 
	@ISBN varchar(20)
as
begin

	if not exists (               
		select * from Usuario    
		where idUsuario = @idUsuario
	)
	begin
		print 'Este usuário não foi encontrado nos registros.';
		return;
	end;

	if not exists (
		select * from Livro 
		where ISBN = @ISBN
	)
	begin
	print 'Não temos este livro cadastrado na biblioteca.';
	return;
end;

if not exists (
	select * from Livro 
	where ISBN = @ISBN
	and qtdDisponivel > 0
)
begin
	print 'Livro indisponível na biblioteca.';
	return;
end;

if exists (
	select * from Emprestimo
	where idUsuario = @idUsuario
	and situacao = 'atrasado'
)
begin
	print 'Usuário não pode receber um novo livro pois possui um empréstimo atrasado.';
	return;
end;

insert into Emprestimo
(idUsuario, ISBN, dataEmprestimo, previsaoDevolucao, situacao)
values
( 
	@idUsuario,
	@ISBN,
	getdate(),
	dateadd(day, 7, getdate()), 
	'ativo'
);

update Livro
set qtdDisponivel = qtdDisponivel - 1 
where ISBN = @ISBN;

print 'Emprestimo concluído. Você deve devolver o livro no máximo em: '
+ convert(varchar(10), dateadd(day, 7, getdate()), 103); -- descobri essa forma para converter em data, que garante o formato brasileiro 
                                                         -- cast aparentemente nao garante o formato de data brasileiro, por isso optei pelo convert e parametro 103.
end;

-- teste da procedure 
exec EmprestarLivro 1, '9788535914849';
select * from Emprestimo;


-- criacao da procedure de devolução
create procedure DevolverLivro
	@idEmprestimo int

as
begin

	if not exists (
		select * from Emprestimo
		where idEmprestimo = @idEmprestimo
	)
	begin
		print 'Este id de empréstimo não foi encontrado nos registros.';
		return;
	end;

	if exists (
		select * from Emprestimo
		where idEmprestimo = @idEmprestimo
		and situacao = 'devolvido'
	)
	begin
		print 'Este livro já foi devolvido.';
		return;
	end;

	update Emprestimo
	set
		dataRealDevolucao = getdate(),
		situacao = 'devolvido'
	where idEmprestimo = @idEmprestimo;
	
	update Livro
	set qtdDisponivel = qtdDisponivel + 1
	where ISBN = 
	(
		select ISBN from Emprestimo
		where idEmprestimo = @idEmprestimo
	);

	print 'Devolução realizada com sucesso!';

end;

-- teste da procedure
select * from Emprestimo;
exec DevolverLivro 1;
select * from Livro;


-- criacao da procedure de atualizacao da situacao
create procedure AtualizaSituacaoEmprestimo
as
begin

	update Emprestimo
	set situacao = 'atrasado'
	where situacao = 'ativo' and previsaoDevolucao < getdate();

	select *
	from Emprestimo
	where situacao = 'atrasado';

end;

-- teste da procedure
exec EmprestarLivro 1, '9788532508692';
select * from Emprestimo;

update Emprestimo
set previsaoDevolucao = '2026-12-10'
where idEmprestimo = 2;

exec AtualizaSituacaoEmprestimo;
select * from Emprestimo;

exec DevolverLivro 2;


-- criacao de uma procedure para exibir os atrasos de devolucao
create procedure VisualizarAtrasados
as 
begin

	print 'Emprestimos em atraso:'

	select
		U.nomeCompleto as Usuario,
		L.titulo as Livro,
		E.previsaoDevolucao as PrevisaoDevolucao,
		E.situacao as Situacao
	from Emprestimo E inner join Usuario U on E.idUsuario = U.idUsuario
	inner join Livro L on E.ISBN = L.ISBN 
	where E.situacao = 'atrasado';
end;


-- testes finais (populando as tabelas utilizando as procedures)
exec EmprestarLivro 1, '9788535914849';
exec EmprestarLivro 2, '9788532508692';
exec EmprestarLivro 3, '9788535914849';
exec EmprestarLivro 4, '9788576573008';
exec EmprestarLivro 5, '9788520925688';
exec EmprestarLivro 6, '9788525432599';
exec EmprestarLivro 7, '9788532530793';
exec EmprestarLivro 8, '9788533613379';
exec EmprestarLivro 9, '9788535909557';
exec EmprestarLivro 10, '9788539004110';


exec DevolverLivro 3;
exec DevolverLivro 4;
exec DevolverLivro 7;
exec DevolverLivro 8;
exec DevolverLivro 9;

update Emprestimo
set previsaoDevolucao = '2026-12-05' -- pra forçar uma data atrasada
where idEmprestimo = 6;
exec AtualizaSituacaoEmprestimo;
exec VisualizarAtrasados;