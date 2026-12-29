# Loja | Info Mais Sistemas

Loja de demonstração em Ruby on Rails e PostgreSQL. O catálogo inclui fotos, carrinho, cadastro de clientes e finalização de pedidos com baixa de estoque. Um trigger no PostgreSQL registra as alterações de estoque.

## Rodar no Windows, macOS ou Linux

Instale o [Git](https://git-scm.com/downloads) e o [Docker Desktop](https://www.docker.com/products/docker-desktop/). No Linux também é possível usar Docker Engine com o plugin Compose. Inicie o Docker e aguarde o serviço ficar disponível.

No terminal, execute:

```sh
git clone https://github.com/fredkunert/loja.git
cd loja
docker compose up --build
```

A primeira execução baixa as dependências, prepara o PostgreSQL e inicializa dois produtos de exemplo. Abra [http://localhost:3000](http://localhost:3000). Se a porta 3000 estiver ocupada, altere apenas a porta do computador em `compose.yaml`, por exemplo para `127.0.0.1:3001:3000`, e acesse a porta 3001.

Para parar, pressione Ctrl+C. Para iniciar novamente, use `docker compose up`. Depois de atualizar o código, use `docker compose up --build`. Os volumes do Docker preservam o banco e as imagens mesmo após `docker compose down`. O comando `docker compose down -v` apaga os dois volumes e todos os registros locais.

## Testar a loja

1. Cadastre uma conta com dados fictícios. A loja verifica se o CPF tem 11 dígitos e exige uma senha de pelo menos 8 caracteres.
2. Adicione a camiseta ao carrinho e finalize a compra. Volte ao catálogo para conferir a baixa no estoque.
3. Para administrar produtos, abra outro terminal na pasta do projeto e execute:

```sh
docker compose exec web bin/rails console
```

No console Ruby, substitua o e-mail pelo da conta que você acabou de cadastrar:

```ruby
Customer.find_by!(email: "seu-email@exemplo.com").update!(admin: true)
exit
```

Atualize a vitrine com a conta logada. Os botões de cadastro, edição e exclusão aparecem para administradores. Cada produto aceita uma foto JPG, PNG ou WebP de até 5 MB. A exclusão retira o produto da vitrine e preserva o histórico.

## Instalação sem Docker

Use Ruby 3.4.13, Bundler 2.6.9 e PostgreSQL 17 com o cliente `psql` no PATH. O usuário local precisa ter permissão para criar bancos. Confira a conexão em `config/database.yml` ou configure `DATABASE_URL` para o seu banco de desenvolvimento.

```sh
bundle install
bin/rails db:prepare
bin/rails server
```

Para rodar os testes com o banco separado `loja_test`, use `bin/rails db:test:prepare` e `bin/rails test`. Se usar `DATABASE_URL`, confira que o ambiente de teste aponta para um banco exclusivo de testes.

O projeto usa `db/structure.sql` para preservar o trigger do PostgreSQL. Cada instalação tem seu próprio banco e suas próprias fotos. As contas, compras e imagens enviadas em outro computador ficam naquele ambiente.
