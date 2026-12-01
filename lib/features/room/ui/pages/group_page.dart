import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:livekit_manager/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/room/ui/pages/teacher_page.dart';
import 'package:livekit_manager/features/room/ui/widgets/controls.dart';
import 'package:livekit_manager/features/room/ui/widgets/group/group_students.dart';
import 'package:livekit_manager/features/user/bloc/users_cubit/users_cubit.dart';

/// Group activity page: read-only grid of the group members and the call controls.
class GroupPage extends StatelessWidget {
  const GroupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<UsersCubit, UsersInitial>(
      listenWhen: (p, c) => c.done,
      listener: (context, state) {
        context.read<RoomCubit>().setExpectedUsers(state.result);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tiny = TeacherPage.isTiny(constraints.biggest);
          final padding = tiny ? 6.0 : 12.0;

          return Scaffold(
            body: Padding(
              padding: EdgeInsets.fromLTRB(padding, padding, padding, 0),
              child: Column(
                children: [
                  const Expanded(child: GroupStudents()),
                  ControlsWidget(compact: tiny, showClassTools: false),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
