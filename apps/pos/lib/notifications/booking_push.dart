/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

/// Whether a push of [type] (the server's `data.type`) is about an online booking.
bool isBookingPush(String? type) => type?.startsWith('booking.') ?? false;
