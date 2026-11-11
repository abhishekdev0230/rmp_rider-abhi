// ignore_for_file: deprecated_member_use

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/common/app_colors.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';
import '../../../../core/utils/custom_loader.dart';
import '../../../../core/utils/custom_text.dart';
import '../../application/home_bloc.dart';

class ServicesModuleWidget extends StatelessWidget {
  final HomeBloc home;

  const ServicesModuleWidget({super.key, required this.home});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return BlocProvider.value(
      value: home,
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          final homeBloc = context.read<HomeBloc>();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: size.width * 0.03),
              MyText(
                text: AppLocalizations.of(context)!.allServices,
                textStyle: Theme.of(context).textTheme.headlineSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColorDark,
                    ),
              ),
              SizedBox(height: size.width * 0.0),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 2,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.65,
                ),
                itemCount: homeBloc.rideModules.length,
                itemBuilder: (context, index) {
                  final module = homeBloc.rideModules.elementAt(index);
                  final isSelected =
                      module.name == homeBloc.selectedServiceType!.name;

                  return InkWell(
                    onTap: () {
                      debugPrint('Service ID: ${module.id}');
                      if (homeBloc.pickupAddressList.isNotEmpty) {
                        if (module.serviceType == 'normal') {
                          if (module.transportType == 'delivery') {
                            homeBloc.add(ServiceTypeChangeEvent(
                                transportType: module.transportType,
                                serviceTypeIndex: 1,
                                vehicleType: module.name,
                                serviceId: module.id));
                          } else {
                            homeBloc.add(ServiceTypeChangeEvent(
                                transportType: module.transportType,
                                serviceTypeIndex: 0,
                                vehicleType: module.name,
                                serviceId: module.id));
                          }
                        } else if (module.serviceType == 'rental') {
                          homeBloc.add(ServiceTypeChangeEvent(
                              transportType: module.transportType,
                              serviceTypeIndex: 2,
                              vehicleType: module.name,
                              serviceId: module.id));
                        } else if (module.serviceType == 'outstation') {
                          homeBloc.add(ServiceTypeChangeEvent(
                              transportType: module.transportType,
                              serviceTypeIndex: 3,
                              vehicleType: module.name,
                              serviceId: module.id));
                        }
                      }
                    },
                    child: Column(
                      children: [
                        Container(
                          height: size.width * 0.18,
                          width: size.width * 0.22,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary.withOpacity(0.1)
                                : Colors.grey[100],
                            borderRadius: BorderRadius.circular(15),
                            border: isSelected
                                ? Border.all(color: AppColors.primary, width: 1.5)
                                : null,
                          ),
                          child: Center(
                            child: CachedNetworkImage(
                              imageUrl: module.menuIcon,
                              fit: BoxFit.contain,
                              height: size.width * 0.15,
                              width: size.width * 0.15,
                              placeholder: (context, url) => const Center(
                                child: Loader(),
                              ),
                              errorWidget: (context, url, error) => Icon(
                                Icons.directions_car,
                                size: size.width * 0.08,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        MyText(
                          text: module.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textStyle: Theme.of(context)
                              .textTheme
                              .bodySmall!
                              .copyWith(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                          textAlign: TextAlign.center,
                        )
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
