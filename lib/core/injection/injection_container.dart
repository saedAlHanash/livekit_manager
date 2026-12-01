import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:livekit_manager/features/home/bloc/home_cubit/home_cubit.dart';
import 'package:livekit_manager/features/home/bloc/homes_cubit/homes_cubit.dart';
import 'package:livekit_manager/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/setting/bloc/setting_cubit/setting_cubit.dart';
import 'package:livekit_manager/features/setting/bloc/settings_cubit/settings_cubit.dart';
import 'package:livekit_manager/features/user/bloc/user_cubit/user_cubit.dart';
import 'package:livekit_manager/features/user/bloc/users_cubit/users_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:livekit_manager/features/mms/bloc/room_cubit/room_cubit.dart';
import 'package:livekit_manager/features/mms/bloc/user_control_cubit/user_control_cubit.dart';
import 'package:livekit_manager/features/room/bloc/user_control_cubit/user_control_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //region setting
  sl.registerFactory(() => SettingCubit());
  sl.registerFactory(() => SettingsCubit());
  //endregion

  //region room
  sl.registerFactory(() => RoomCubit());
  sl.registerFactory(() => MMSRoomCubit());
  sl.registerFactory(() => UserControlCubit());
  //endregion

  //region user
  sl.registerFactory(() => UserCubit());
  sl.registerFactory(() => UsersCubit());
  sl.registerFactory(() => MMSUserControlCubit());
  //endregion

  //region home
  sl.registerFactory(() => HomeCubit());
  sl.registerFactory(() => HomesCubit());
  //endregion

  //region Core

  sl.registerLazySingleton(() => GlobalKey<NavigatorState>());

  //endregion

  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
}
