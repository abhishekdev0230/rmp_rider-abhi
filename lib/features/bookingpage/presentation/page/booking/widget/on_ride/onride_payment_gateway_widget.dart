import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/utils/custom_button.dart';
import '../../../../../../../core/utils/custom_text.dart';
import '../../../../../../../l10n/app_localizations.dart';
import '../../../../../../account/application/acc_bloc.dart';
import '../../../../../../home/domain/models/user_details_model.dart';
import '../../../../../application/booking_bloc.dart';
import '../../../../../../../core/utils/custom_snack_bar.dart';

class OnridePaymentGatewayWidget extends StatelessWidget {
  final BuildContext cont;
  final List<PaymentGatewayData> walletPaymentGatways;
  const OnridePaymentGatewayWidget(
      {super.key, required this.cont, required this.walletPaymentGatways});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return BlocProvider(
      create: (context) =>
          AccBloc()..add(GetWalletHistoryListEvent(pageIndex: 1)),
      child: BlocBuilder<AccBloc, AccState>(builder: (context, state) {
        return walletPaymentGatways.isNotEmpty
            ? SafeArea(
                child: Column(
                  children: [
                    SizedBox(height: size.width * 0.05),
                    Expanded(
                      child: ListView.builder(
                        itemCount: walletPaymentGatways.length,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemBuilder: (_, index) {
                          return Column(
                            children: [
                              (walletPaymentGatways[index].enabled == true)
                                  ? InkWell(
                                      onTap: () {
                                        context.read<AccBloc>().add(
                                            PaymentOnTapEvent(
                                                selectedPaymentIndex: index));
                                      },
                                      child: Container(
                                        width: size.width * 0.9,
                                        padding:
                                            EdgeInsets.all(size.width * 0.02),
                                        margin: EdgeInsets.only(
                                            bottom: size.width * 0.025),
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(5),
                                            border: Border.all(
                                                width: 0.5,
                                                color: Theme.of(context)
                                                    .primaryColorDark
                                                    .withAlpha(
                                                        (0.5 * 255).toInt()))),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  Container(
                                                    padding: EdgeInsets.all(
                                                        size.width * 0.05),
                                                  ),
                                                  MyText(
                                                      text:
                                                          walletPaymentGatways[
                                                                  index]
                                                              .gateway
                                                              .toString(),
                                                      textStyle: Theme
                                                              .of(context)
                                                          .textTheme
                                                          .bodyMedium!
                                                          .copyWith(
                                                              color: Theme.of(
                                                                      context)
                                                                  .primaryColorDark,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600)),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              width: size.width * 0.05,
                                              height: size.width * 0.05,
                                              decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                      width: 1.5,
                                                      color: Theme.of(context)
                                                          .primaryColorDark)),
                                              alignment: Alignment.center,
                                              child: Container(
                                                width: size.width * 0.03,
                                                height: size.width * 0.03,
                                                decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: (context
                                                                .read<AccBloc>()
                                                                .choosenPaymentIndex ==
                                                            index)
                                                        ? Theme.of(context)
                                                            .primaryColorDark
                                                        : Colors.transparent),
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    )
                                  : Container(),
                            ],
                          );
                        },
                      ),
                    ),
                    CustomButton(
                      buttonName: AppLocalizations.of(cont)!.pay,
                      // onTap: () async {
                      //   Navigator.pop(cont);
                      //   context.read<BookingBloc>().add(
                      //         OnRidePaymentWebViewUrlEvent(
                      //           currencySymbol: context
                      //               .read<BookingBloc>()
                      //               .requestData!
                      //               .requestedCurrencySymbol,
                      //           from: '1',
                      //           requestId: context
                      //               .read<BookingBloc>()
                      //               .requestData!
                      //               .id,
                      //           money: (context
                      //                       .read<BookingBloc>()
                      //                       .requestData!
                      //                       .isBidRide ==
                      //                   1)
                      //               ? context
                      //                   .read<BookingBloc>()
                      //                   .requestData!
                      //                   .acceptedRideFare
                      //               : context
                      //                   .read<BookingBloc>()
                      //                   .requestData!
                      //                   .requestEtaAmount,
                      //           url: walletPaymentGatways[context
                      //                   .read<AccBloc>()
                      //                   .choosenPaymentIndex!]
                      //               .url,
                      //           userId: context
                      //               .read<BookingBloc>()
                      //               .requestData!
                      //               .userId
                      //               .toString(),
                      //         ),
                      //       );
                      // }

                      onTap: () {
                        if (context.read<AccBloc>().choosenPaymentIndex == 0) {
                          showToast(message: "Please select a payment method");
                        } else {
                          final accBloc = context.read<AccBloc>();

                          if (accBloc.choosenPaymentIndex == null) {
                            return;
                          }

                          final gateway = walletPaymentGatways[
                              accBloc.choosenPaymentIndex!];
                          final bookingBloc = context.read<BookingBloc>();
                          final requestData = bookingBloc.requestData!;

                          // Calculate amount considering bid ride and driver tips
                          final amount = (requestData.isBidRide == 1)
                              ? requestData.acceptedRideFare
                              : requestData.requestEtaAmount;

                          if (gateway.gateway
                              .toLowerCase()
                              .contains("razorpay")) {
                            // Razorpay payment for on-ride trip
                            Navigator.pop(cont);
                            context.read<AccBloc>().add(
                                  RazorpayPayNowEventTrip(
                                    amount: amount,
                                    requestId: requestData.id,
                                  ),
                                );
                          } else {
                            // Original web view payment flow (commented but kept for reference)
                            // Navigator.pop(cont);
                            // context.read<BookingBloc>().add(
                            //       OnRidePaymentWebViewUrlEvent(
                            //         currencySymbol: context
                            //             .read<BookingBloc>()
                            //             .requestData!
                            //             .requestedCurrencySymbol,
                            //         from: '1',
                            //         requestId: context
                            //             .read<BookingBloc>()
                            //             .requestData!
                            //             .id,
                            //         money: (context
                            //                     .read<BookingBloc>()
                            //                     .requestData!
                            //                     .isBidRide ==
                            //                 1)
                            //             ? context
                            //                 .read<BookingBloc>()
                            //                 .requestData!
                            //                 .acceptedRideFare
                            //             : context
                            //                 .read<BookingBloc>()
                            //                 .requestData!
                            //                 .requestEtaAmount,
                            //         url: walletPaymentGatways[context
                            //                 .read<AccBloc>()
                            //                 .choosenPaymentIndex!]
                            //             .url,
                            //         userId: context
                            //             .read<BookingBloc>()
                            //             .requestData!
                            //             .userId
                            //             .toString(),
                            //       ),
                            //     );

                            // Use WalletPageReUpdateEvents for non-Razorpay gateways
                            Navigator.pop(cont);
                            context.read<BookingBloc>().add(
                                  WalletPageReUpdateEvents(
                                    currencySymbol:
                                        requestData.requestedCurrencySymbol,
                                    from: '1',
                                    requestId: requestData.id,
                                    money: amount,
                                    url: gateway.url,
                                    userId: requestData.userId.toString(),
                                  ),
                                );
                          }
                        }
                      },
                    ),
                    SizedBox(height: size.width * 0.1)
                  ],
                ),
              )
            : const SizedBox();
      }),
    );
  }
}
