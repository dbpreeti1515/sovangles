import 'package:flutter/material.dart';
import 'package:sovangels/features/home_section/controllers/map_controller.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

String getDirectionsErrorMessage(
  String status, {
  required TravelMode travelMode,
  required BuildContext context,
}) {
  switch (status) {
    case 'ZERO_RESULTS':
      return _zeroResultsMessage(travelMode, context);

    case 'NOT_FOUND':
      return AppStrings.weCouldntFindOneOfTheSelectedLocationsPleaseTryAgain(
        context,
      );

    case 'MAX_WAYPOINTS_EXCEEDED':
      return AppStrings.tooManyStopsWereAddedToThisRoute(context);

    case 'MAX_ROUTE_LENGTH_EXCEEDED':
      return AppStrings.theRouteIsTooLongToBeProcessed(context);

    case 'INVALID_REQUEST':
      return AppStrings.somethingWentWrongWithTheRouteRequestPleaseTryAgain(
        context,
      );

    case 'OVER_DAILY_LIMIT':
    case 'OVER_QUERY_LIMIT':
      return AppStrings.routeServiceIsTemporarilyUnavailablePleaseTryAgainLater(
        context,
      );

    case 'REQUEST_DENIED':
      return AppStrings.routeAccessWasDeniedPleaseCheckAppPermissions(context);

    case 'UNKNOWN_ERROR':
      return AppStrings.aTemporaryErrorOccurredPleaseTryAgain(context);

    default:
      return AppStrings.unableToFetchRoutesAtTheMoment(context);
  }
}

String _zeroResultsMessage(TravelMode mode, BuildContext context) {
  switch (mode) {
    case TravelMode.walking:
      return AppStrings.noWalkingRoutesFoundBetweenSelectedLocations(context);

    case TravelMode.bicycling:
      return AppStrings.noBicycleFriendlyRoutesAvailableForThisPath(context);

    case TravelMode.transit:
      return AppStrings.noPublicTransportRoutesFoundForThisRoute(context);

    case TravelMode.driving:
    default:
      return AppStrings.noRoutesFoundBetweenSelectedLocations(context);
  }
}
