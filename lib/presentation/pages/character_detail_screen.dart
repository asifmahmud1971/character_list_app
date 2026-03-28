import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/app/app_dependency.dart';
import '../../domain/entities/character.dart';
import '../cubit/character_detail_cubit.dart';

class CharacterDetailScreen extends StatefulWidget {
  final Character character;
  const CharacterDetailScreen({super.key, required this.character});

  @override
  State<CharacterDetailScreen> createState() => _CharacterDetailScreenState();
}

class _CharacterDetailScreenState extends State<CharacterDetailScreen> {
  late CharacterDetailCubit _cubit;

  static const _bgColor = Color(0xFF1B1B25);
  static const _cardColor = Color(0xFF151D2A);
  static const _labelColor = Color(0xFF7E849A);
  static const _blueTextColor = Color(0xFF90BBE7);
  static const _iconGreen = Color(0xFF8CDC59);

  @override
  void initState() {
    super.initState();
    _cubit = instance.get<CharacterDetailCubit>();
    _cubit.fetchCharacter(widget.character.id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: PopScope(
        canPop: false,
        onPopInvoked: (didPop) {
          if (didPop) return;
          final updatedCharacter = _cubit.state.character;
          Navigator.pop(context, updatedCharacter);
        },
        child: Scaffold(
          backgroundColor: _bgColor,
          body: BlocBuilder<CharacterDetailCubit, CharacterDetailState>(
            builder: (context, state) {
              if (state.status == CharacterDetailStatus.loading) {
                return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF7B61FF)));
              }
              if (state.status == CharacterDetailStatus.error) {
                return Center(
                    child: Text(state.error ?? 'Error',
                        style: const TextStyle(color: Colors.white)));
              }

              final c = state.character;
              if (c == null) return const SizedBox();

              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    backgroundColor: _bgColor,
                    expandedHeight: 280.h,
                    pinned: true,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context, c),
                    ),
                  title: Text(c.name,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  actions: [
                    IconButton(
                      icon: Icon(
                        c.isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: c.isFavorite ? Colors.red : Colors.white,
                      ),
                      onPressed: _cubit.toggleFavorite,
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: CachedNetworkImage(
                      imageUrl: c.image,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) =>
                          Container(color: const Color(0xFF222222)),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Container(
                    color: _bgColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: 20.h),
                        Center(
                          child: Text(c.name,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28.sp,
                                  fontWeight: FontWeight.bold)),
                        ),
                        SizedBox(height: 6.h),
                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 10.w, height: 10.h,
                                decoration: BoxDecoration(
                                  color: _statusColor(c.status),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Text(c.status,
                                  style: TextStyle(
                                      color: _statusColor(c.status),
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                        SizedBox(height: 24.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          child: Container(
                            decoration: BoxDecoration(
                                color: _cardColor,
                                borderRadius: BorderRadius.circular(12.r)),
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                            child: Column(
                              children: [
                                _infoRow('Species', c.species),
                                SizedBox(height: 12.h),
                                _infoRow('Gender', c.gender),
                                if (c.type.isNotEmpty) ...[
                                  SizedBox(height: 12.h),
                                  _infoRow('Type', c.type),
                                ],
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),
                        _sectionLabel('ORIGIN'),
                        _locationCard(c.originName),
                        SizedBox(height: 14.h),
                        _sectionLabel('LAST KNOWN LOCATION'),
                        _locationCard(c.locationName),
                        SizedBox(height: 14.h),
                        _sectionLabel('EPISODES (${c.episode.length})'),
                        _episodesGrid(c.episode),
                        SizedBox(height: 32.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          child: Column(
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _showEditDialog(context, c),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF7B61FF),
                                  side: const BorderSide(color: Color(0xFF7B61FF)),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r)),
                                  minimumSize: Size(double.infinity, 48.h),
                                ),
                                icon: const Icon(Icons.edit_outlined),
                                label: const Text('Edit Character'),
                              ),
                              SizedBox(height: 10.h),
                              OutlinedButton.icon(
                                onPressed: () => _cubit.resetOverride(c.id),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.redAccent,
                                  side: const BorderSide(color: Colors.redAccent),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r)),
                                  minimumSize: Size(double.infinity, 48.h),
                                ),
                                icon: const Icon(Icons.restore),
                                label: const Text('Reset to API Data'),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 32.h),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      ),
    );
  }

  Widget _infoRow(String label, String value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(color: _labelColor, fontSize: 13.sp)),
          Text(value,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500)),
        ],
      );

  Widget _sectionLabel(String label) => Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        child: Text(label,
            style: TextStyle(
                color: _labelColor,
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2)),
      );

  Widget _locationCard(String name) => Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Container(
          decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(10.r)),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            children: [
              Icon(Icons.public, color: _iconGreen, size: 18.sp),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(name,
                    style: TextStyle(
                        color: _blueTextColor,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500)),
              ),
              Icon(Icons.chevron_right, color: _labelColor, size: 20.sp),
            ],
          ),
        ),
      );

  Widget _episodesGrid(List<String> episodes) {
    if (episodes.isEmpty) return const SizedBox();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: episodes.map((url) {
          final epNum = url.split('/').last;
          return Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(color: const Color(0xFF263248)),
            ),
            child: Text('Ep $epNum',
                style: TextStyle(color: _blueTextColor, fontSize: 12.sp)),
          );
        }).toList(),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'alive':
        return Colors.green;
      case 'dead':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showEditDialog(BuildContext context, Character character) {
    final nameCtrl = TextEditingController(text: character.name);
    final statusCtrl = TextEditingController(text: character.status);
    final speciesCtrl = TextEditingController(text: character.species);
    final typeCtrl = TextEditingController(text: character.type);
    final genderCtrl = TextEditingController(text: character.gender);
    final originCtrl = TextEditingController(text: character.originName);
    final locationCtrl = TextEditingController(text: character.locationName);

    Widget field(String label, TextEditingController ctrl) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextField(
            controller: ctrl,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: label,
              labelStyle: const TextStyle(color: Colors.white54),
              enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24)),
              focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF7B61FF))),
            ),
          ),
        );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _cardColor,
        title: const Text('Edit Character',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              field('Name', nameCtrl),
              field('Status', statusCtrl),
              field('Species', speciesCtrl),
              field('Type', typeCtrl),
              field('Gender', genderCtrl),
              field('Origin Name', originCtrl),
              field('Location Name', locationCtrl),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7B61FF),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              _cubit.updateCharacter(character.copyWith(
                name: nameCtrl.text,
                status: statusCtrl.text,
                species: speciesCtrl.text,
                type: typeCtrl.text,
                gender: genderCtrl.text,
                originName: originCtrl.text,
                locationName: locationCtrl.text,
              ));
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
