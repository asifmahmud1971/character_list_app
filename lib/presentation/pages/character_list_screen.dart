import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/app/app_dependency.dart';
import '../../domain/entities/character.dart';
import '../cubit/character_list_cubit.dart';
import 'character_detail_screen.dart';

class CharacterListScreen extends StatefulWidget {
  const CharacterListScreen({super.key});

  @override
  State<CharacterListScreen> createState() => _CharacterListScreenState();
}

class _CharacterListScreenState extends State<CharacterListScreen> {
  final ScrollController _scrollController = ScrollController();
  late CharacterListCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = instance.get<CharacterListCubit>();
    _cubit.fetchCharacters();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _cubit.fetchCharacters();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: const Color(0xFF111111),
        appBar: AppBar(
          title: const Text('Characters',
              style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: Icon(Icons.info_outline, color: Colors.white, size: 24.sp),
            ),
          ],
        ),
        body: BlocBuilder<CharacterListCubit, CharacterListState>(
          builder: (context, state) {
            if (state.status == CharacterListStatus.initial) {
              return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF7B61FF)));
            }

            if (state.status == CharacterListStatus.error &&
                state.characters.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off, size: 60, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text('Network Error',
                        style: TextStyle(color: Colors.white, fontSize: 18)),
                    const SizedBox(height: 8),
                    Text(state.error ?? 'Something went wrong',
                        style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7B61FF)),
                      onPressed: () => _cubit.fetchCharacters(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              color: const Color(0xFF7B61FF),
              onRefresh: _cubit.refreshCharacters,
              child: GridView.builder(
                controller: _scrollController,
                padding: EdgeInsets.all(12.w),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 6.w,
                  mainAxisSpacing: 6.h,
                  childAspectRatio: 0.65,
                ),
                itemCount: state.characters.length +
                    (state.hasReachedMax ? 0 : 1),
                itemBuilder: (context, index) {
                  if (index >= state.characters.length) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: CircularProgressIndicator(
                            color: Color(0xFF7B61FF)),
                      ),
                    );
                  }
                  final character = state.characters[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push<Character?>(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CharacterDetailScreen(character: character),
                        ),
                      ).then((updatedChar) {
                        if (updatedChar != null) {
                          _cubit.syncUpdatedCharacter(updatedChar);
                        }
                      });
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4.r),
                      child: Container(
                        color: const Color(0xFF1E212B),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: CachedNetworkImage(
                                imageUrl: character.image,
                                fit: BoxFit.cover,
                                errorWidget: (context, url, error) =>
                                    Container(color: const Color(0xFF222222)),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                  left: 8.w, right: 8.w, top: 6.h, bottom: 8.h),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    character.name,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    character.status,
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11.sp,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
