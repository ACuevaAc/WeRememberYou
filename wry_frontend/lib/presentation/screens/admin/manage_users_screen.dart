import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import 'package:wry_frontend/core/theme/app_colors.dart';
import 'package:wry_frontend/core/utils/app_snackbar.dart';
import 'package:wry_frontend/models/user_model.dart';
import 'package:wry_frontend/presentation/screens/admin/edit_user_dialog.dart';
import 'package:wry_frontend/providers/auth_provider.dart';
import 'package:wry_frontend/providers/user_provider.dart';

enum _UserFilter { all, caregivers, patients, inactive }

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final _searchController = TextEditingController();
  _UserFilter _filter = _UserFilter.all;
  String _query = '';
  int? _busyUserId;
  bool _requested = false;
  bool _sessionExpired = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    if (!_requested && mounted) setState(() => _requested = true);

    final token = context.read<AuthProvider>().token;
    if (token == null) {
      if (mounted) setState(() => _sessionExpired = true);
      return;
    }

    if (_sessionExpired && mounted) setState(() => _sessionExpired = false);

    final provider = context.read<UserProvider>();
    await provider.fetchUsers(token);

    if (!mounted) return;
    if (provider.errorMessage != null && provider.users.isNotEmpty) {
      AppSnackBar.error(context, provider.errorMessage!);
    }
  }

  String? _requireToken() {
    final token = context.read<AuthProvider>().token;
    if (token == null) {
      AppSnackBar.error(context, 'La sesión ha caducado.');
    }
    return token;
  }

  List<UserModel> _visibleUsers(List<UserModel> users) {
    final query = _query.trim().toLowerCase();

    return users
        .where((user) {
          if (_filter == _UserFilter.caregivers && user.role != 'u') {
            return false;
          }
          if (_filter == _UserFilter.patients && user.role != 'p') return false;
          if (_filter == _UserFilter.inactive && user.isActive) return false;
          if (query.isEmpty) return true;

          return user.name.toLowerCase().contains(query) ||
              user.email.toLowerCase().contains(query) ||
              (user.phone?.toLowerCase().contains(query) ?? false);
        })
        .toList(growable: false);
  }

  Future<void> _toggleUser(UserModel user) async {
    final token = _requireToken();
    if (token == null) return;

    final provider = context.read<UserProvider>();
    setState(() => _busyUserId = user.id);
    final ok = await provider.toggleActive(user.id, token);
    if (!mounted) return;
    setState(() => _busyUserId = null);

    if (ok) {
      AppSnackBar.success(
        context,
        user.isActive ? 'Usuario desactivado.' : 'Usuario activado.',
      );
      return;
    }

    AppSnackBar.error(
      context,
      provider.errorMessage ?? 'No se pudo actualizar el usuario.',
    );
  }

  Future<void> _deleteUser(UserModel user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Borrar usuario'),
          content: Text('¿Quieres borrar a ${user.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Borrar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final token = _requireToken();
    if (token == null) return;

    final provider = context.read<UserProvider>();
    setState(() => _busyUserId = user.id);
    final ok = await provider.deleteUser(user.id, token);
    if (!mounted) return;
    setState(() => _busyUserId = null);

    if (ok) {
      AppSnackBar.success(context, 'Usuario borrado.');
      return;
    }

    AppSnackBar.error(
      context,
      provider.errorMessage ?? 'No se pudo borrar el usuario.',
    );
  }

  Future<void> _editUser(UserModel user) async {
    final result = await showDialog<EditUserResult>(
      context: context,
      builder: (_) => EditUserDialog(user: user),
    );

    if (result == null || !mounted) return;

    final token = _requireToken();
    if (token == null) return;

    final provider = context.read<UserProvider>();
    setState(() => _busyUserId = user.id);
    final ok = await provider.updateUser(
      id: user.id,
      token: token,
      name: result.name,
      email: result.email,
      role: result.role,
      phone: result.phone.isEmpty ? null : result.phone,
    );
    if (!mounted) return;
    setState(() => _busyUserId = null);

    if (ok) {
      AppSnackBar.success(context, 'Usuario actualizado.');
      return;
    }

    AppSnackBar.error(
      context,
      provider.errorMessage ?? 'No se pudo actualizar el usuario.',
    );
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _filter = _UserFilter.all;
    });
  }

  Widget _message(String text) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(text, textAlign: TextAlign.center),
      ),
    );
  }

  Widget _error(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _loadUsers,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Buscar por nombre, correo o teléfono',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Actualizar lista',
                onPressed: provider.isLoading ? null : _loadUsers,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              ChoiceChip(
                label: const Text('Todos'),
                selected: _filter == _UserFilter.all,
                onSelected: (_) => setState(() => _filter = _UserFilter.all),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Cuidadores'),
                selected: _filter == _UserFilter.caregivers,
                onSelected: (_) =>
                    setState(() => _filter = _UserFilter.caregivers),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Pacientes'),
                selected: _filter == _UserFilter.patients,
                onSelected: (_) =>
                    setState(() => _filter = _UserFilter.patients),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Inactivos'),
                selected: _filter == _UserFilter.inactive,
                onSelected: (_) =>
                    setState(() => _filter = _UserFilter.inactive),
              ),
            ],
          ),
        ),
        if (provider.isLoading && provider.users.isNotEmpty)
          const LinearProgressIndicator(minHeight: 2),
        Expanded(child: _buildBody(provider)),
      ],
    );
  }

  Widget _buildBody(UserProvider provider) {
    if (!_requested || (provider.isLoading && provider.users.isEmpty)) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_sessionExpired) {
      return _error('La sesión ha caducado. Vuelve a iniciar sesión.');
    }

    if (provider.errorMessage != null && provider.users.isEmpty) {
      return _error(provider.errorMessage!);
    }

    if (provider.users.isEmpty) {
      return _message('No hay usuarios registrados.');
    }

    final users = _visibleUsers(provider.users);

    if (users.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No se encontraron usuarios.'),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _clearFilters,
                child: const Text('Limpiar filtros'),
              ),
            ],
          ),
        ),
      );
    }

    return SlidableAutoCloseBehavior(
      child: RefreshIndicator(
        onRefresh: _loadUsers,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: users.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final user = users[index];
            final busy = _busyUserId == user.id;

            return Slidable(
              key: ValueKey(user.id),
              startActionPane: ActionPane(
                motion: const DrawerMotion(),
                extentRatio: 0.46,
                children: [
                  SlidableAction(
                    onPressed: (_) => _editUser(user),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    icon: Icons.edit_outlined,
                    label: 'Editar',
                    borderRadius: BorderRadius.circular(12),
                  ),
                  SlidableAction(
                    onPressed: (_) => _toggleUser(user),
                    backgroundColor: user.isActive
                        ? AppColors.warning
                        : AppColors.success,
                    foregroundColor: Colors.white,
                    icon: user.isActive
                        ? Icons.block_outlined
                        : Icons.check_circle_outline,
                    label: user.isActive ? 'Desactivar' : 'Activar',
                    borderRadius: BorderRadius.circular(12),
                  ),
                ],
              ),
              endActionPane: ActionPane(
                motion: const DrawerMotion(),
                extentRatio: 0.28,
                children: [
                  SlidableAction(
                    onPressed: (_) => _deleteUser(user),
                    backgroundColor: AppColors.danger,
                    foregroundColor: Colors.white,
                    icon: Icons.delete_outline,
                    label: 'Borrar',
                    borderRadius: BorderRadius.circular(12),
                  ),
                ],
              ),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text(user.initials)),
                  title: Text(
                    user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${user.roleLabel} · ${user.isActive ? 'Activo' : 'Inactivo'}',
                      ),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                  onTap: busy ? null : () => _editUser(user),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
