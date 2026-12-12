//
//  SPEPlayer.h
//  Spedition
//
//  Created by Hanzzo on 16.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "SPENode.h"
#import "SPEConstants.h"

@interface SPEPlayer : NSObject <NSCoding>

typedef NS_ENUM(NSInteger, TruckType)
{
    van,
    truck,
    trailer
};

@property (nonatomic) BOOL isAI;
@property (nonatomic) NSString *name;
@property (nonatomic) UIColor *color;

@property (nonatomic) SPENode *position;
@property (nonatomic) NSInteger money;
@property (nonatomic) NSInteger score;
@property (nonatomic) TruckType truckType;
@property (nonatomic) NSMutableArray *contracts;
@property (nonatomic) NSUInteger capacity;
@property (nonatomic) NSUInteger loadedCargo;
@property (nonatomic) SPENode* lastDestination;

- (instancetype)initWithName:(NSString *)name
                        isAI:(BOOL)isAI
                   withColor:(UIColor *)color;



@end
