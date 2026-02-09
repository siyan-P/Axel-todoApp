import 'package:axel_todos_app/presentation/blocs/app/app_bloc.dart';
import 'package:axel_todos_app/presentation/blocs/auth/auth_bloc.dart';
import 'package:axel_todos_app/presentation/blocs/todo/todo_bloc.dart';
import 'package:axel_todos_app/core/routes/routes.dart';
import 'package:axel_todos_app/presentation/screens/home/widgets/todo_components.dart';
import 'package:axel_todos_app/core/utils/app_snack_bar.dart';
import 'package:axel_todos_app/core/utils/debouncer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _debouncer = Debouncer(milliseconds: 500);
  bool _showScrollToTop = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<TodoBloc>().add(TodoFetch());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<TodoBloc>().add(TodoFetch());
    }

    // Show/Hide scroll to top button
    if (_scrollController.offset > 400 && !_showScrollToTop) {
      setState(() => _showScrollToTop = true);
    } else if (_scrollController.offset <= 400 && _showScrollToTop) {
      setState(() => _showScrollToTop = false);
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.8);
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: Stack(
        children: [
          // Background decorative elements
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),

          CustomScrollView(
            controller: _scrollController,
            slivers: [
              // AppBar Sliver
              SliverAppBar(
                expandedHeight: 160,
                floating: false,
                pinned: true,
                snap: false,
                elevation: 0,
                backgroundColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.primary.withOpacity(0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'My Todos',
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.5,
                                      ),
                                ),
                                Row(
                                  children: [
                                    _buildIconButton(
                                      icon: Icons.settings_outlined,
                                      onPressed: () => Navigator.pushNamed(
                                        context,
                                        Routes.settings,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _buildIconButton(
                                      icon: Icons.person_outline,
                                      onPressed: () {
                                        final authState = context
                                            .read<AuthBloc>()
                                            .state;
                                        if (authState is AuthSuccess) {
                                          Navigator.pushNamed(
                                            context,
                                            Routes.profile,
                                            arguments: authState.user.id,
                                          );
                                        } else {
                                          final appState = context
                                              .read<AppBloc>()
                                              .state;
                                          if (appState is AppAuthenticated) {
                                            Navigator.pushNamed(
                                              context,
                                              Routes.profile,
                                              arguments: appState.user.id,
                                            );
                                          }
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Stay organized and productive',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Search Bar Sliver
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search todos...',
                        hintStyle: TextStyle(
                          color: theme.colorScheme.onSurface.withOpacity(0.5),
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: theme.colorScheme.onSurface.withOpacity(0.5),
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Icons.clear_rounded,
                                  color: theme.colorScheme.onSurface
                                      .withOpacity(0.5),
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  context.read<TodoBloc>().add(TodoSearch(''));
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 20,
                        ),
                      ),
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontSize: 16,
                      ),
                      onChanged: (value) {
                        _debouncer.run(() {
                          context.read<TodoBloc>().add(TodoSearch(value));
                        });
                      },
                    ),
                  ),
                ),
              ),

              // Stats Sliver (Optional - shows counts)
              BlocBuilder<TodoBloc, TodoState>(
                builder: (context, state) {
                  final total = state.todos.length;
                  final completed = state.todos
                      .where((todo) => todo.completed)
                      .length;
                  final pending = total - completed;

                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              context,
                              value: total.toString(),
                              label: 'Total',
                              icon: Icons.list_alt_rounded,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              context,
                              value: completed.toString(),
                              label: 'Completed',
                              icon: Icons.check_circle_rounded,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              context,
                              value: pending.toString(),
                              label: 'Pending',
                              icon: Icons.pending_actions_rounded,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              // Todos List Sliver
              BlocConsumer<TodoBloc, TodoState>(
                listener: (context, state) {
                  if (state.status == TodoStatus.failure &&
                      state.todos.isNotEmpty) {
                    AppSnackBar.show(
                      context,
                      state.errorMessage ?? "Action failed",
                      isError: true,
                    );
                  }
                },
                builder: (context, state) {
                  if (state.status == TodoStatus.loading &&
                      state.todos.isEmpty) {
                    return const SliverFillRemaining(
                      child: Center(child: TodoLoadingSkeleton()),
                    );
                  }

                  if (state.status == TodoStatus.failure &&
                      state.todos.isEmpty) {
                    return SliverFillRemaining(
                      child: TodoErrorWidget(
                        message: state.errorMessage ?? "An error occurred",
                        onRetry: () =>
                            context.read<TodoBloc>().add(TodoRefresh()),
                      ),
                    );
                  }

                  if (state.todos.isEmpty &&
                      state.status == TodoStatus.success) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.checklist_rounded,
                                size: 60,
                                color: theme.colorScheme.onSurface.withOpacity(
                                  0.4,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'No todos found',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: theme.colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _searchController.text.isEmpty
                                  ? 'Create your first todo!'
                                  : 'Try a different search term',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface.withOpacity(
                                  0.6,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            if (_searchController.text.isEmpty)
                              ElevatedButton.icon(
                                onPressed: () {
                                  // Add todo functionality
                                },
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('Add Todo'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.primary,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index >= state.todos.length) {
                            return state.hasReachedMax
                                ? const SizedBox.shrink()
                                : Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 20,
                                    ),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  );
                          }
                          return TodoListItem(todo: state.todos[index]);
                        },
                        childCount: state.hasReachedMax
                            ? state.todos.length
                            : state.todos.length + 1,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          // Scroll to top button
          if (_showScrollToTop)
            Positioned(
              bottom: 100,
              right: 20,
              child: GestureDetector(
                onTap: _scrollToTop,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.arrow_upward_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        icon: Icon(icon, size: 20, color: Colors.white),
        onPressed: onPressed,
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 12),
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}
