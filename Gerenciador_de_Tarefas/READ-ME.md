Gerenciador de Tarefas em Zig
Projeto simples em Zig para gerenciar tarefas: adicionar, listar, remover, salvar e carregar tarefas de um arquivo texto.

Pré-requisitos
Zig instalado na versão 0.12.x ou superior
Download Zig

Terminal configurado para UTF-8 (Windows) para exibir corretamente acentos e caracteres especiais.

Configurando o terminal no Windows (para UTF-8)
No terminal PowerShell ou CMD, rode:

chcp 65001

Isso muda a codificação para UTF-8, permitindo exibir corretamente caracteres com acentos e símbolos.

Como compilar e executar
Primeiro adicone o caminho onde se encontra a pasta zig.exe na suas variaveis de ambiente na PATH, pronto tudo certo.
Abra o terminal na pasta do projeto e rode:


zig run gerenciador_tarefas.zig


Como usar
Ao executar, o programa mostrará um menu interativo com opções:

1. Listar tarefas
2. Adicionar tarefa
3. Remover tarefa
4. Salvar e sair
Escolha:
1: Mostra as tarefas atuais, com status [x] (pendente) ou [v] (concluída).

2: Permite digitar o nome de uma nova tarefa para adicionar.

3: Remove uma tarefa informando o índice (número) dela.

4: Salva as tarefas no arquivo tarefas.txt e sai do programa.

Arquivo de tarefas
As tarefas são salvas no arquivo tarefas.txt na mesma pasta.

Você pode editar esse arquivo manualmente, desde que siga o formato:

v Nome da tarefa concluída
x Nome da tarefa pendente

Detalhes técnicos
O programa usa o std.ArrayList para armazenar tarefas dinamicamente.

O arquivo é lido e escrito em UTF-8 para suportar acentos.

A memória é gerenciada manualmente com um alocador padrão (std.heap.page_allocator).

Exemplo de uso

1. Listar tarefas
2. Adicionar tarefa
3. Remover tarefa
4. Salvar e sair
Escolha: 2
Digite o nome da tarefa: Estudar matemática básica

1. Listar tarefas
2. Adicionar tarefa
3. Remover tarefa
4. Salvar e sair
Escolha: 1

[0] x: Estudar matemática básica
