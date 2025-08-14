const std = @import("std");

const Task = struct {
    name: []const u8,
    completed: bool,
};

const Allocator = std.mem.Allocator;

fn add_task(tasks: *std.ArrayList(Task), allocator: Allocator, name: []const u8) void {
    const name_copy = allocator.dupe(u8, name) catch unreachable;
    tasks.append(Task{
        .name = name_copy,
        .completed = false,
    }) catch unreachable;
}

fn remove_task(tasks: *std.ArrayList(Task), allocator: Allocator, index: usize) void {
    if (index < tasks.items.len) {
        allocator.free(tasks.items[index].name);
        tasks.items[index] = tasks.items[tasks.items.len - 1];
        _ = tasks.pop();
    } else {
        std.debug.print("Erro: Índice inválido\n", .{});
    }
}

fn list_tasks(tasks: *std.ArrayList(Task)) void {
    for (tasks.items, 0..) |task, index| {
        const status = if (task.completed) "v" else "x";
        std.debug.print("[{}] {s}: {s}\n", .{ index, status, task.name });
    }
}

fn save_tasks(tasks: *std.ArrayList(Task), filename: []const u8) !void {
    const file = try std.fs.cwd().createFile(filename, .{ .truncate = true });
    defer file.close();

    for (tasks.items) |task| {
        const status = if (task.completed) "v " else "x ";
        try file.writeAll(status);
        try file.writeAll(task.name);
        try file.writeAll("\n");
    }
}

fn load_tasks(tasks: *std.ArrayList(Task), allocator: Allocator, filename: []const u8) !void {
    const file = try std.fs.cwd().openFile(filename, .{});
    defer file.close();

    tasks.clearRetainingCapacity();

    var buffer: [256]u8 = undefined;
    var reader = std.io.bufferedReader(file.reader());
    const stream = reader.reader();

    while (true) {
        const line = try stream.readUntilDelimiterOrEof(&buffer, '\n');
        if (line == null) break;

        const l = line.?;
        if (l.len < 2) continue;

        const status_char = l[0];
        const completed = status_char == 'v';

        const raw_name = l[2..];
        const name = std.mem.trim(u8, raw_name, " \r\n");

        const name_copy = try allocator.dupe(u8, name);
        try tasks.append(Task{
            .name = name_copy,
            .completed = completed,
        });
    }
}

fn free_tasks(tasks: *std.ArrayList(Task), allocator: Allocator) void {
    for (tasks.items) |task| {
        allocator.free(task.name);
    }
    tasks.deinit();
}

pub fn main() void {
    const allocator = std.heap.page_allocator;
    var tasks = std.ArrayList(Task).init(allocator);
    defer free_tasks(&tasks, allocator);

    const filename = "tarefas.txt";

    // Tenta carregar tarefas salvas anteriormente
    load_tasks(&tasks, allocator, filename) catch |err| {
        std.debug.print("Erro ao carregar tarefas: {}\n", .{err});
    };

    const stdin = std.io.getStdIn().reader();
    var buffer: [128]u8 = undefined;

    while (true) {
        std.debug.print("\n1. Listar tarefas\n2. Adicionar tarefa\n3. Remover tarefa\n4. Salvar e sair\nEscolha: ", .{});
        const choice = stdin.readUntilDelimiterOrEof(&buffer, '\n') catch continue;
        if (choice == null) break;

        const input = std.mem.trim(u8, choice.?, " \r\n");

        if (std.mem.eql(u8, input, "1")) {
            list_tasks(&tasks);
        } else if (std.mem.eql(u8, input, "2")) {
            std.debug.print("Digite o nome da tarefa: ", .{});
            const line = stdin.readUntilDelimiterOrEof(&buffer, '\n') catch continue;
            if (line) |task_name| {
                const clean = std.mem.trim(u8, task_name, " \r\n");
                add_task(&tasks, allocator, clean);
            }
        } else if (std.mem.eql(u8, input, "3")) {
            std.debug.print("Digite o índice da tarefa a remover: ", .{});
            const line = stdin.readUntilDelimiterOrEof(&buffer, '\n') catch continue;
            if (line) |idx_line| {
                const idx_str = std.mem.trim(u8, idx_line, " \r\n");
                const parsed = std.fmt.parseInt(usize, idx_str, 10) catch {
                    std.debug.print("Índice inválido!\n", .{});
                    continue;
                };
                remove_task(&tasks, allocator, parsed);
            }
        } else if (std.mem.eql(u8, input, "4")) {
            save_tasks(&tasks, filename) catch |err| {
                std.debug.print("Erro ao salvar: {}\n", .{err});
            };
            break;
        } else {
            std.debug.print("Opção inválida!\n", .{});
        }
    }
}
