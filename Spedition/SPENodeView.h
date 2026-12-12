//
//  SPENodeView.h
//  Spedition
//
//  Created by Hanzzo on 16.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SPENode.h"
#import "SPEConstants.h"

@interface SPENodeView : UIView
@property SPENode *node;
@property UIImage *image;

-(instancetype)initWithNode:(SPENode *)node;

@end
