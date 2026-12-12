//
//  SPEGameSettings.h
//  Spedition
//
//  Created by Hanzzo on 22.4.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "SPEGameEngine.h"

#define SPE_DEFAULT_CARD_LIMIT      40
#define SPE_DEFAULT_USE_AUCTION     YES
#define SPE_DEFAULT_MAP_TYPE        europe
#define SPE_DEFAULT_EXPIRE          10

@interface SPEGameSettings : NSObject <NSCoding>

@property (nonatomic) NSUInteger cardLimit;
@property (nonatomic) NSUInteger expireContracts;
@property (nonatomic) BOOL useAuction;
@property (nonatomic) MapType mapType;


-(id)initWithCardLimit:(NSUInteger)cardLimit
        withUseAuction:(BOOL)useAuction
           withMapType:(MapType)mapType
   withExpireContracts:(NSUInteger)expireCOntracts;
@end
