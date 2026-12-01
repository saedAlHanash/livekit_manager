import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lk_assistant/core/api_manager/api_url.dart';

import 'package:lk_assistant/core/app/app_widget.dart';
import 'package:lk_assistant/core/injection/injection_container.dart';
import 'package:lk_assistant/core/util/shared_preferences.dart';
import 'package:lk_assistant/features/home/bloc/home_cubit/home_cubit.dart';
import 'package:lk_assistant/features/home/bloc/homes_cubit/homes_cubit.dart';
import 'package:lk_assistant/features/home/bloc/sharing_token_cubit/sharing_token_cubit.dart';
import 'package:lk_assistant/features/home/ui/pages/home_page.dart';
import 'package:lk_assistant/features/home/ui/pages/homes_page.dart';
import 'package:lk_assistant/features/room/bloc/room_cubit/room_cubit.dart';
import 'package:lk_assistant/features/room/bloc/rooms_cubit/rooms_cubit.dart';
import 'package:lk_assistant/features/room/ui/pages/rooms_page.dart';
import 'package:lk_assistant/features/setting/bloc/setting_cubit/setting_cubit.dart';
import 'package:lk_assistant/features/setting/bloc/settings_cubit/settings_cubit.dart';
import 'package:lk_assistant/features/setting/ui/pages/setting_page.dart';
import 'package:lk_assistant/features/setting/ui/pages/settings_page.dart';
import 'package:lk_assistant/features/splash/ui/spalsh_page.dart';
import 'package:lk_assistant/features/user/bloc/user_cubit/user_cubit.dart';
import 'package:lk_assistant/features/user/bloc/users_cubit/users_cubit.dart';
import 'package:lk_assistant/features/user/ui/pages/user_page.dart';
import 'package:lk_assistant/features/user/ui/pages/users_page.dart';

final goRouter = GoRouter(
  navigatorKey: sl<GlobalKey<NavigatorState>>(),
  routes: [
    //region setting

    ///setting
    GoRoute(
      path: RouteName.setting,
      name: RouteName.setting,
      builder: (_, state) {
        String settingId = state.uri.queryParameters['id'] ?? '';
        return MultiBlocProvider(
          providers: [BlocProvider(create: (context) => sl<SettingCubit>()..getData(settingId: settingId))],
          child: SettingPage(),
        );
      },
    ),

    ///settings
    GoRoute(
      path: RouteName.settings,
      name: RouteName.settings,
      builder: (_, state) {
        return MultiBlocProvider(
          providers: [BlocProvider(create: (context) => sl<SettingsCubit>()..getData())],
          child: SettingsPage(),
        );
      },
    ),
    //endregion

    //region room

    ///room
    GoRoute(
      path: RouteName.room,
      name: RouteName.room,
      builder: (_, state) {
        return MultiBlocProvider(
          providers: [BlocProvider(create: (context) => sl<RoomCubit>())],
          child: Container(),
        );
      },
    ),

    ///rooms
    GoRoute(
      path: RouteName.rooms,
      name: RouteName.rooms,
      builder: (_, state) {
        return MultiBlocProvider(
          providers: [BlocProvider(create: (context) => sl<RoomsCubit>()..getData())],
          child: RoomsPage(),
        );
      },
    ),
    //endregion

    //region user

    ///user
    GoRoute(
      path: RouteName.user,
      name: RouteName.user,
      builder: (_, state) {
        String userId = state.uri.queryParameters['id'] ?? '';
        return MultiBlocProvider(
          providers: [BlocProvider(create: (context) => sl<UserCubit>()..getData(userId: userId))],
          child: UserPage(),
        );
      },
    ),

    ///users
    GoRoute(
      path: RouteName.users,
      name: RouteName.users,
      builder: (_, state) {
        return MultiBlocProvider(
          providers: [BlocProvider(create: (context) => sl<UsersCubit>()..getData())],
          child: UsersPage(),
        );
      },
    ),
    //endregion

    //region home

    ///home
    GoRoute(
      path: RouteName.home,
      name: RouteName.home,
      builder: (context, state) {
        String link = state.uri.queryParameters['link'] ?? state.uri.queryParameters['url'] ?? wsLink;
        String token = state.uri.queryParameters['token'] ?? '';
        String theme = state.uri.queryParameters['theme'] ?? '';

        if (theme.isNotEmpty) {
          if (theme == 'dark') {
            MyApp.changeTheme(context, ThemeMode.dark);
          } else if (theme == 'light') {
            AppSharedPreference.setThemeMode(ThemeMode.light);
            MyApp.changeTheme(context, ThemeMode.light);
          }
        } else {
          AppSharedPreference.setThemeMode(ThemeMode.system);
        }

        String homeId = state.uri.queryParameters['id'] ?? '';
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) => sl<HomeCubit>()..getData(homeId: homeId)),
            BlocProvider(create: (context) => sl<SharingTokenCubit>()),
          ],
          child: HomePage(link: link, token: token),
        );
      },
    ),

    ///homes
    GoRoute(
      path: RouteName.homes,
      name: RouteName.homes,
      builder: (_, state) {
        return MultiBlocProvider(
          providers: [BlocProvider(create: (context) => sl<HomesCubit>()..getData())],
          child: HomesPage(),
        );
      },
    ),
    //endregion

    //region splash
    ///Splash
    GoRoute(
      path: RouteName.splash,
      name: RouteName.splash,
      builder: (_, state) {
        return SplashScreenPage(queryParameters: state.uri.queryParameters);
      },
    ),

    //endregion
  ],
);

class RouteName {
  static const setting = '/setting';
  static const settings = '/settings';

  static const room = '/room';
  static const rooms = '/rooms';

  static const user = '/user';
  static const users = '/users';

  static const home = '/home';
  static const homes = '/homes';

  static const splash = '/';
}
