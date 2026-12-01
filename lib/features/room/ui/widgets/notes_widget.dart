import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/core/strings/enum_manager.dart';
import 'package:livekit_manager/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/room/data/request/setting_message.dart';
import 'package:livekit_manager/generated/l10n.dart';
import 'package:m_cubit/util.dart';

/// Raised hands and messages from the students (cached per room).
class NotesWidget extends StatelessWidget {
  const NotesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return BlocBuilder<RoomCubit, RoomInitial>(
      builder: (context, state) {
        final items = state.visibleNotes;

        return Column(
          crossAxisAlignment: .stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: DrawableText(
                      text: items.isEmpty ? s.notes : '${s.notes} (${items.length})',
                      fontWeight: .bold,
                      size: 14.0,
                    ),
                  ),
                  if (state.raiseHands.isNotEmpty)
                    IconButton(
                      tooltip: s.clearNotes,
                      onPressed: context.read<RoomCubit>().clearNotes,
                      icon: ImageMultiType(url: Icons.cleaning_services_rounded, width: 20.0),
                    ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: DrawableText(
                        text: s.noNotes,
                        color: AppColorManager.grey,
                        size: 12.0,
                        textAlign: .center,
                        padding: const EdgeInsets.all(12.0),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                      itemCount: items.length,
                      separatorBuilder: (context, i) => const SizedBox(height: 8.0),
                      itemBuilder: (context, i) => _NoteTile(item: items[i]),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _NoteTile extends StatelessWidget {
  const _NoteTile({required this.item});

  final LkMessage item;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cubit = context.read<RoomCubit>();
    final isHand = item.action == ManagerActions.raiseHand;

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(10.0, 8.0, 4.0, 8.0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(color: isHand ? AppColorManager.secondColor : Colors.white12),
      ),
      child: Row(
        crossAxisAlignment: .start,
        spacing: 8.0,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2.0),
            child: ImageMultiType(
              url: isHand ? Icons.pan_tool_outlined : Icons.chat_bubble_outline,
              color: isHand ? AppColorManager.ampere : AppColorManager.grey,
              width: 18.0,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: .stretch,
              spacing: 2.0,
              children: [
                DrawableText(
                  text: item.name,
                  fontWeight: .bold,
                  size: 13.0,
                  maxLines: 1,
                  matchParent: true,
                  drawableAlin: .between,
                  drawableEnd: DrawableText(
                    text: '${item.createdAt?.formatDateTime1}',
                    size: 9.0,
                    color: AppColorManager.grey,
                  ),
                ),
                DrawableText(
                  text: isHand ? s.wantsToJoinOrGetPermission : item.message,
                  size: 12.0,
                  matchParent: true,
                ),
                if (isHand)
                  Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Row(
                      spacing: 8.0,
                      children: [
                        Expanded(
                          child: _NoteAction(
                            label: s.allowToSpeak,
                            icon: Icons.check_circle,
                            color: AppColorManager.green,
                            onTap: () {
                              cubit.choseUser(item.userId);
                              cubit.deleteFromCache([item.id]);
                            },
                          ),
                        ),
                        Expanded(
                          child: _NoteAction(
                            label: s.dismiss,
                            icon: Icons.cancel,
                            color: AppColorManager.red,
                            onTap: () => cubit.deleteFromCache([item.id]),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (!isHand)
            IconButton(
              tooltip: s.delete,
              visualDensity: .compact,
              onPressed: () => cubit.deleteFromCache([item.id]),
              icon: ImageMultiType(url: Icons.delete_outline_rounded, width: 18.0),
            ),
        ],
      ),
    );
  }
}

class _NoteAction extends StatelessWidget {
  const _NoteAction({required this.label, required this.icon, required this.color, required this.onTap});

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(8.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(8.0),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
          child: DrawableText(
            text: label,
            size: 11.0,
            color: color,
            maxLines: 1,
            textAlign: .center,
            matchParent: true,
            drawablePadding: 4.0,
            drawableStart: ImageMultiType(url: icon, color: color, width: 16.0),
          ),
        ),
      ),
    );
  }
}
