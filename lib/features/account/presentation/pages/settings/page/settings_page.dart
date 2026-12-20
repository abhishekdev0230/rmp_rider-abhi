import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/features/account/presentation/widgets/menu_options.dart';
import 'package:restart_tagxi/features/auth/presentation/pages/login_page.dart';
import 'package:restart_tagxi/features/account/presentation/pages/profile/page/profile_info_page.dart';
import '../../../../../../common/common.dart';
import '../../../../../../core/utils/custom_appbar.dart';
import '../../../../../../core/utils/custom_dialoges.dart';
import '../../../../../../core/utils/custom_loader.dart';
import '../../../../../../core/utils/custom_snack_bar.dart';
import '../../../../../../core/utils/custom_text.dart';
import '../../../../../../l10n/app_localizations.dart';
import '../../../../application/acc_bloc.dart';
import 'delete_account.dart';
import 'faq_page.dart';
import 'map_settings.dart';
import 'terms_privacy_policy_view_page.dart';

class SettingsPage extends StatelessWidget {
  static const String routeName = '/settingsPage';
  final SettingsPageArguments args;
  const SettingsPage({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return BlocProvider(
      create: (context) => AccBloc()
        ..add(AccGetDirectionEvent())
        ..add(GetAppVersionEvent()),
      child: BlocListener<AccBloc, AccState>(
        listener: (context, state) async {
          if (state is DeleteAccountLoadingState) {
            CustomLoader.loader(context);
          } else if (state is DeleteAccountFailureState) {
            CustomLoader.dismiss(context);
            if (context.mounted) {
              showToast(
                isError: true,
                message: state.errorMessage.isNotEmpty
                    ? state.errorMessage
                    : 'Unable to delete account. Please try again.',
              );
            }
          } else if (state is LogoutLoadingState) {
            Navigator.of(context).pop();
            CustomLoader.loader(context);
          } else if (state is LogoutFailureState) {
            CustomLoader.dismiss(context);
            if (context.mounted) {
              showToast(message: state.errorMessage);
            }
          } else if (state is LogoutSuccess) {
            CustomLoader.dismiss(context);
            await AppSharedPreference.setLoginStatus(false);
            await AppSharedPreference.setToken('');
            await AppSharedPreference.clearProfileCompleted();
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(
                  context, LoginPage.routeName, (route) => false);
            }
          } else if (state is DeleteAccountSuccess) {
            CustomLoader.dismiss(context);
            await AppSharedPreference.setLoginStatus(false);
            await AppSharedPreference.setToken('');
            await AppSharedPreference.clearProfileCompleted();
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                DeleteAccount.routeName,
                (route) => false,
              );
            }
          }
        },
        child: BlocBuilder<AccBloc, AccState>(builder: (context, state) {
          final accBloc = context.read<AccBloc>();
          return Directionality(
              textDirection: context.read<AccBloc>().textDirection == 'rtl'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomAppBar(
                        title: AppLocalizations.of(context)!.settings,
                        automaticallyImplyLeading: true,
                        titleFontSize: 18,
                      ),
                      SizedBox(height: size.height * 0.03),
                      MenuOptions(
                        label: AppLocalizations.of(context)!.theme,
                        icon: Theme.of(context).brightness == Brightness.dark
                            ? Icons.dark_mode
                            : Icons.light_mode,
                        showTheme: true,
                        onTap: () {},
                      ),
                      FutureBuilder<bool>(
                        future: AppSharedPreference.getProfileCompleted(),
                        builder: (context, snapshot) {
                          final completed = snapshot.data ?? true;
                          if (completed) return const SizedBox.shrink();
                          return MenuOptions(
                            label:
                                AppLocalizations.of(context)!.personalInformation,
                            icon: Icons.person,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                ProfileInfoPage.routeName,
                                arguments: ProfileInfoPageArguments(
                                  userData: args.userData,
                                ),
                              );
                            },
                          );
                        },
                      ),
                      // If you comment this, also change in HomeBloc GetUserDetails change MapType
                      if (args.userData.enableMapAppearanceChange == '1')
                        MenuOptions(
                          label: AppLocalizations.of(context)!.mapAppearance,
                          icon: Icons.map,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              MapSettingsPage.routeName,
                            );
                          },
                        ),
                      MenuOptions(
                        label: AppLocalizations.of(context)!.faq,
                        icon: Icons.question_answer,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            FaqPage.routeName,
                          );
                        },
                      ),
                      MenuOptions(
                        label:
                            AppLocalizations.of(context)!.privacyPolicyAccounts,
                        icon: Icons.privacy_tip,
                        onTap: () async {
                          Navigator.pushNamed(
                              context, TermsPrivacyPolicyViewPage.routeName,
                              arguments: TermsAndPrivacyPolicyArguments(
                                  isPrivacyPolicy: true));
                        },
                      ),
                      MenuOptions(
                        label: AppLocalizations.of(context)!.deleteAccount,
                        icon: Icons.delete_forever,
                        textColor: AppColors.errorLight,
                        onTap: () {
                          showDialog(
                            context: context,
                            barrierColor: Theme.of(context).shadowColor,
                            builder: (dialogContext) {
                              return BlocProvider.value(
                                value: accBloc,
                                child: CustomDoubleButtonDialoge(
                                  title:
                                      '${AppLocalizations.of(context)!.deleteAccount}?',
                                  content:
                                      AppLocalizations.of(context)!.deleteText,
                                  noBtnName: AppLocalizations.of(context)!.no,
                                  yesBtnName: AppLocalizations.of(context)!.yes,
                                  yesBtnColor: AppColors.red,
                                  yesBtnFunc: () {
                                    Navigator.of(dialogContext).pop();
                                    accBloc.add(DeleteAccountEvent());
                                  },
                                ),
                              );
                            },
                          );
                        },
                      ),
                      MenuOptions(
                        label: AppLocalizations.of(context)!.logout,
                        icon: Icons.logout,
                        onTap: () {
                          showDialog(
                            context: context,
                            barrierColor: Theme.of(context).shadowColor,
                            builder: (BuildContext _) {
                              return BlocProvider.value(
                                value: BlocProvider.of<AccBloc>(context),
                                child: CustomDoubleButtonDialoge(
                                  title: AppLocalizations.of(context)!
                                      .comeBackSoon,
                                  content:
                                      AppLocalizations.of(context)!.logoutText,
                                  noBtnName: AppLocalizations.of(context)!.no,
                                  yesBtnName: AppLocalizations.of(context)!.yes,
                                  yesBtnFunc: () {
                                    context.read<AccBloc>().add(LogoutEvent());
                                  },
                                ),
                              );
                            },
                          );
                        },
                      ),
                      const Spacer(),
                      Center(
                          child: MyText(
                        text: 'V ${accBloc.appVersion}',
                        textStyle: Theme.of(context)
                            .textTheme
                            .bodySmall!
                            .copyWith(color: Theme.of(context).dividerColor),
                      )),
                      SizedBox(height: size.width * 0.05),
                    ],
                  ),
                ),
              ));
        }),
      ),
    );
  }
}
