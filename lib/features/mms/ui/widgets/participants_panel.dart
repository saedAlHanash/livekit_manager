import 'package:drawable_text/drawable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_multi_type/image_multi_type.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_manager/core/extensions/extensions.dart';
import 'package:livekit_manager/core/strings/app_color_manager.dart';
import 'package:livekit_manager/core/widgets/my_text_form_widget.dart';
import 'package:livekit_manager/features/mms/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/mms/ui/widgets/item_user.dart';
import 'package:livekit_manager/features/mms/ui/widgets/item_user_lt.dart';
import 'package:livekit_manager/generated/l10n.dart';

/// One panel for everyone in the room, split by role into tabs.
/// The role filters are the same ones the old three columns used.
class ParticipantsPanel extends StatefulWidget {
  const ParticipantsPanel({super.key});

  @override
  State<ParticipantsPanel> createState() => _ParticipantsPanelState();
}

class _ParticipantsPanelState extends State<ParticipantsPanel> {
  String _query = '';

  List<Participant> _filter(List<Participant> list) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return list;
    return list.where((e) => e.displayName.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MMSRoomCubit, MMSRoomInitial>(
      builder: (context, state) {
        final speakers = _filter(state.speakers);
        final audiences = _filter(
          state.participant.where((e) => e.userType.isUser && !e.permissions.canPublish).toList(),
        );
        final managers = _filter(state.participant.where((e) => !e.userType.isUser).toList());
        final selectedId = state.selectedParticipant?.identity;

        return Container(
          decoration: BoxDecoration(
            color: AppColorManager.appBarColor,
            borderRadius: BorderRadius.circular(12.0).r,
          ),
          clipBehavior: .hardEdge,
          child: DefaultTabController(
            length: 3,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(12.0, 12.0, 12.0, 4.0).r,
                  child: MyTextFormWidget(
                    hint: S.of(context).search,
                    onChanged: (value) => setState(() => _query = value),
                    iconWidget: ImageMultiType(url: Icons.search, width: 20.0.r, height: 20.0.r),
                  ),
                ),
                TabBar(
                  labelPadding: EdgeInsets.symmetric(horizontal: 4.0).r,
                  tabs: [
                    _CountTab(label: S.of(context).speakers, count: speakers.length),
                    _CountTab(label: S.of(context).audiences, count: audiences.length),
                    _CountTab(label: S.of(context).managers, count: managers.length),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _ParticipantList(
                        items: speakers,
                        itemBuilder: (p) => ItemUserSpeaker(participant: p),
                      ),
                      _ParticipantList(
                        items: audiences,
                        itemBuilder: (p) => ItemUserRemoteLT(participant: p, isSelected: p.identity == selectedId),
                      ),
                      _ParticipantList(
                        items: managers,
                        itemBuilder: (p) => ItemUserRemoteLT(participant: p, isSelected: p.identity == selectedId),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CountTab extends StatelessWidget {
  const _CountTab({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: DrawableText(
        text: label,
        size: 13.0.sp,
        maxLines: 1,
        drawablePadding: 6.0.w,
        drawableEnd: Container(
          padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 1.0).r,
          decoration: BoxDecoration(
            color: AppColorManager.secondColor.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(10.0).r,
          ),
          child: DrawableText(text: '$count', size: 11.0.sp),
        ),
      ),
    );
  }
}

class _ParticipantList extends StatelessWidget {
  const _ParticipantList({required this.items, required this.itemBuilder});

  final List<Participant> items;
  final Widget Function(Participant p) itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: DrawableText(
          text: S.of(context).noParticipants,
          color: AppColorManager.grey,
          textAlign: .center,
        ),
      );
    }
    return ListView.separated(
      padding: EdgeInsets.all(12.0).r,
      itemCount: items.length,
      separatorBuilder: (_, _) => 10.0.verticalSpace,
      itemBuilder: (_, i) => itemBuilder(items[i]),
    );
  }
}
