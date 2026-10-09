import 'package:flutter/material.dart';
import 'package:floor_plan_builder/floor_plan_builder.dart';

void main() {
  runApp(const FloorPlanDemoApp());
}

class FloorPlanDemoApp extends StatelessWidget {
  const FloorPlanDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Floor Plan Builder Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const DemoHomePage(),
    );
  }
}

class DemoHomePage extends StatefulWidget {
  const DemoHomePage({super.key});

  @override
  State<DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<DemoHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late EditorController _editorController;
  FloorObject? _selectedObject;
  bool _showGrid = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _editorController = EditorController(
      layout: _buildSampleLayout(),
      grid: const GridSystem(columns: 20, rows: 20, snapEnabled: true),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _editorController.dispose();
    super.dispose();
  }

  FloorLayout _buildSampleLayout() {
    return FloorLayout(
      name: 'Sample Restaurant',
      objects: [
        // Walls
        WallObject(
          id: 'wall-top',
          x: 0.0, y: 0.0,
          width: 1.0, height: 0.02,
          label: 'North Wall',
        ),
        WallObject(
          id: 'wall-bottom',
          x: 0.0, y: 0.98,
          width: 1.0, height: 0.02,
        ),
        WallObject(
          id: 'wall-left',
          x: 0.0, y: 0.0,
          width: 0.02, height: 1.0,
        ),
        WallObject(
          id: 'wall-right',
          x: 0.98, y: 0.0,
          width: 0.02, height: 1.0,
        ),
        // Door
        DoorObject(
          id: 'door-1',
          x: 0.4, y: 0.98,
          width: 0.12, height: 0.02,
          label: 'Exit',
          showSwing: true,
        ),
        // Tables
        TableObject(
          id: 'table-1',
          x: 0.05, y: 0.05,
          width: 0.18, height: 0.12,
          label: 'T1',
          seats: 4,
          shape: TableShape.rectangle,
          color: const Color(0xFF4CAF50),
        ),
        TableObject(
          id: 'table-2',
          x: 0.30, y: 0.05,
          width: 0.15, height: 0.15,
          label: 'T2',
          seats: 4,
          shape: TableShape.round,
          color: const Color(0xFF2196F3),
        ),
        TableObject(
          id: 'table-3',
          x: 0.55, y: 0.05,
          width: 0.15, height: 0.15,
          label: 'T3',
          seats: 4,
          shape: TableShape.square,
          color: const Color(0xFFFF9800),
        ),
        TableObject(
          id: 'table-4',
          x: 0.05, y: 0.35,
          width: 0.25, height: 0.12,
          label: 'T4 (VIP)',
          seats: 6,
          shape: TableShape.rectangle,
          color: const Color(0xFF9C27B0),
        ),
        TableObject(
          id: 'table-5',
          x: 0.40, y: 0.35,
          width: 0.18, height: 0.12,
          label: 'T5',
          seats: 4,
          shape: TableShape.rectangle,
          color: const Color(0xFFE91E63),
        ),
        TableObject(
          id: 'table-6',
          x: 0.70, y: 0.35,
          width: 0.22, height: 0.12,
          label: 'T6',
          seats: 8,
          shape: TableShape.rectangle,
          color: const Color(0xFF009688),
        ),
        // Chairs
        ChairObject(
          id: 'chair-1',
          x: 0.06, y: 0.20,
          width: 0.04, height: 0.04,
          label: 'C1',
          color: const Color(0xFF795548),
        ),
        ChairObject(
          id: 'chair-2',
          x: 0.12, y: 0.20,
          width: 0.04, height: 0.04,
          label: 'C2',
          color: const Color(0xFF795548),
        ),
        // Custom
        CustomObject(
          id: 'bar-counter',
          x: 0.05, y: 0.65,
          width: 0.60, height: 0.08,
          label: 'Bar Counter',
          customType: 'counter',
          color: const Color(0xFF795548),
        ),
      ],
    );
  }

  void _addTable() {
    final id = 'table-${DateTime.now().millisecondsSinceEpoch}';
    _editorController.addObject(
      TableObject(
        id: id,
        x: 0.3, y: 0.5,
        width: 0.15, height: 0.1,
        label: 'New',
        seats: 4,
        color: Colors.teal,
      ),
    );
  }

  void _addChair() {
    final id = 'chair-${DateTime.now().millisecondsSinceEpoch}';
    _editorController.addObject(
      ChairObject(
        id: id,
        x: 0.3, y: 0.5,
        width: 0.05, height: 0.05,
        label: 'C',
        color: Colors.brown,
      ),
    );
  }

  void _addWall() {
    final id = 'wall-${DateTime.now().millisecondsSinceEpoch}';
    _editorController.addObject(
      WallObject(
        id: id,
        x: 0.2, y: 0.2,
        width: 0.4, height: 0.02,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Floor Plan Builder'),
        actions: [
          IconButton(
            icon: Icon(_showGrid ? Icons.grid_on : Icons.grid_off),
            tooltip: 'Toggle grid',
            onPressed: () => setState(() => _showGrid = !_showGrid),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'View', icon: Icon(Icons.visibility)),
            Tab(text: 'Edit', icon: Icon(Icons.edit)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildViewTab(),
          _buildEditTab(),
        ],
      ),
    );
  }

  Widget _buildViewTab() {
    return ListenableBuilder(
      listenable: _editorController,
      builder: (context, _) {
        return FloorPlanWidget(
          layout: _editorController.layout,
          showGrid: _showGrid,
          aspectRatio: 16 / 9,
          onObjectTap: (obj) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Tapped: ${obj.label ?? obj.id} (${obj.type.name})',
                ),
                duration: const Duration(seconds: 1),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEditTab() {
    return Column(
      children: [
        // Toolbar
        Material(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.table_restaurant, size: 18),
                  label: const Text('Table'),
                  onPressed: _addTable,
                ),
                TextButton.icon(
                  icon: const Icon(Icons.chair, size: 18),
                  label: const Text('Chair'),
                  onPressed: _addChair,
                ),
                TextButton.icon(
                  icon: const Icon(Icons.horizontal_rule, size: 18),
                  label: const Text('Wall'),
                  onPressed: _addWall,
                ),
                const Spacer(),
                if (_selectedObject != null) ...[
                  IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    tooltip: 'Duplicate',
                    onPressed: () => _editorController.duplicateSelected(),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                    tooltip: 'Delete',
                    onPressed: () {
                      _editorController.deleteSelected();
                      setState(() => _selectedObject = null);
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
        // Editor canvas
        Expanded(
          child: FloorPlanEditor(
            controller: _editorController,
            showGrid: _showGrid,
            aspectRatio: 16 / 9,
            onSelectionChanged: (obj) =>
                setState(() => _selectedObject = obj),
          ),
        ),
        // Selection info panel
        if (_selectedObject != null)
          _buildSelectionPanel(_selectedObject!),
      ],
    );
  }

  Widget _buildSelectionPanel(FloorObject obj) {
    return Container(
      color: Colors.grey.shade100,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Icon(_iconForType(obj.type), size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${obj.label ?? obj.id}  •  ${obj.type.name}'
              '  |  x: ${obj.x.toStringAsFixed(3)}'
              '  y: ${obj.y.toStringAsFixed(3)}'
              '  w: ${obj.width.toStringAsFixed(3)}'
              '  h: ${obj.height.toStringAsFixed(3)}',
              style: const TextStyle(fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: () {
              final json = _editorController.exportJson();
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Layout JSON'),
                  content: SingleChildScrollView(
                    child: SelectableText(
                      json,
                      style: const TextStyle(
                          fontFamily: 'monospace', fontSize: 11),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
            child: const Text('Export JSON'),
          ),
        ],
      ),
    );
  }

  IconData _iconForType(FloorObjectType type) {
    switch (type) {
      case FloorObjectType.table:
        return Icons.table_restaurant;
      case FloorObjectType.chair:
        return Icons.chair;
      case FloorObjectType.wall:
        return Icons.horizontal_rule;
      case FloorObjectType.door:
        return Icons.door_front_door;
      case FloorObjectType.custom:
        return Icons.widgets;
    }
  }
}
