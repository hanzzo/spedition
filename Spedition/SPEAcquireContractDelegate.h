//
//  SPEAcquireContractDelegate.h
//  Spedition
//
//  Created by Hanzzo on 24.3.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol SPEAcquireContractDelegate <NSObject>

-(void)acquireContractCard:(SPEContractCardView*)cv byPlayer:(NSUInteger)playerIndex;

@end
