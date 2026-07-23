import 'package:flutter/material.dart';
import 'task_item.dart';

class TaskManager extends StatefulWidget {
  final List<TaskItem> tasks;
  final Function(String) AddToList;
  final Function(int) Delete;
  final Function(int) Checked;
  final List<TaskItem> Function() getCompletedTasks;
  final List<TaskItem> Function() getUncompletedTasks;
  final String? filter; // null = show all, 'completed' = only completed, 'pending' = only pending

  const TaskManager({
    super.key,
    required this.tasks,
    required this.AddToList,
    required this.Delete,
    required this.Checked,
    required this.getCompletedTasks,
    required this.getUncompletedTasks,
    this.filter,
  });

  @override
  State<TaskManager> createState() => _TaskManagerState();
}

class _TaskManagerState extends State<TaskManager> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<TaskItem> get _visibleTasks {
    if (widget.filter == 'completed') {
      return widget.getCompletedTasks();
    } else if (widget.filter == 'pending') {
      return widget.getUncompletedTasks();
    }
    return widget.tasks;
  }

  void _submitTask() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      widget.AddToList(text);
      _controller.clear();
    }
  }

  String get _title {
    if (widget.filter == 'completed') return 'Completed Tasks';
    if (widget.filter == 'pending') return 'Pending Tasks';
    return 'Task Manager';
  }

  bool get _isMainTaskPage => widget.filter == null;

  @override
  Widget build(BuildContext context) {
    final visibleTasks = _visibleTasks;

    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isMainTaskPage) ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Add a new task...',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                      ),
                      onSubmitted: (_) => _submitTask(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _submitTask,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
            Expanded(
              child: visibleTasks.isEmpty
                  ? Center(
                      child: Text(
                        widget.filter == 'completed'
                            ? 'No completed tasks yet'
                            : widget.filter == 'pending'
                                ? 'No pending tasks'
                                : 'No tasks yet. Add one above!',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: visibleTasks.length,
                      itemBuilder: (context, index) {
                        final task = visibleTasks[index];
                        final originalIndex = widget.tasks.indexOf(task);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: ListTile(
                            leading: Checkbox(
                              value: task.isCompleted,
                              activeColor: Colors.green,
                              onChanged: (_) {
                                widget.Checked(originalIndex);
                              },
                            ),
                            title: Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 16,
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: task.isCompleted
                                    ? Colors.grey
                                    : Colors.black,
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () {
                                widget.Delete(originalIndex);
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}