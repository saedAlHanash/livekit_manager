import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:lk_assistant/core/widgets/app_bar/app_bar_widget.dart';
import 'package:lk_assistant/core/widgets/refresh_widget/refresh_widget.dart';
import 'package:lk_assistant/features/room/bloc/rooms_cubit/rooms_cubit.dart';
import 'package:lk_assistant/features/room/ui/widgets/item_room.dart';

class RoomsPage extends StatelessWidget {
  const RoomsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(),
      body: BlocBuilder<RoomsCubit, RoomsInitial>(
        builder: (context, state) {
          return RefreshWidget(
            isLoading: state.loading,
            onRefresh: () => context.read<RoomsCubit>().getData(newData: true),
            child: ListView.separated(
              itemCount: state.result.length,
              separatorBuilder: (_, i) => 10.0.verticalSpace,
              itemBuilder: (_, i) {
                final item = state.result[i];
                return ItemRoom(room: item);
              },
            ),
          );
        },
      ),
    );
  }
}
