//
//  SPEContractBoardView.m
//  Spedition
//
//  Created by Hanzzo on 26.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEContractBoardView.h"
#import "SPEConstants.h"
#import "SPETools.h"

@implementation SPEContractBoardView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self)
    {
        [self setFrame:CGRectMake(frame.origin.x-UI_HIDE_BOARD_WIDTH,
                                  frame.origin.y,
                                  frame.size.width+UI_HIDE_BOARD_WIDTH,
                                  frame.size.height+UI_SWAP_BOARD_HEIGHT)];

        //self.backgroundColor = [UIColor blueColor];  //[UI_COLOR_BG colorWithAlphaComponent:UI_BOARD_BG_ALPHA];
        
        self.opaque = YES;

        UIView *bgView = [[UIView alloc] initWithFrame:CGRectMake(+UI_HIDE_BOARD_WIDTH,
                                                                  0.0,
                                                                  frame.size.width,
                                                                  frame.size.height)];
        bgView.backgroundColor = [UI_COLOR_BG colorWithAlphaComponent:UI_BOARD_BG_ALPHA];
        [self addSubview:bgView];

        self.edgeView = [[UIView alloc] initWithFrame:CGRectMake(
                                                                 0,
                                                                 0,
                                                                 UI_HIDE_BOARD_WIDTH,
                                                                 frame.size.height+UI_SWAP_BOARD_HEIGHT)];
        //self.edgeView.backgroundColor = [UIColor cyanColor];
        [self addSubview:self.edgeView];

        //UIView *test = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 50, 50)];
        //test.backgroundColor = [UIColor whiteColor];
        //[self addSubview:test];

        self.border = [[UIView alloc] initWithFrame:CGRectMake(0.0,0.0, frame.size.width, frame.size.height)];
        self.border.backgroundColor = [UIColor clearColor];
        self.border.layer.borderWidth = UI_BOARD_BORDER_WIDTH;
        self.border.layer.borderColor = UI_COLOR_FG.CGColor;
        self.border.userInteractionEnabled = YES;
        self.border.clipsToBounds = YES;
        [bgView addSubview:self.border];

        self.captionLabel.textColor = UI_COLOR_FG;
        self.captionLabel.backgroundColor = UI_COLOR_BG;
        self.captionLabel.layer.borderColor = UI_COLOR_FG.CGColor;
        self.captionLabel.layer.borderWidth = UI_BOARD_BORDER_WIDTH;
        self.captionLabel.textAlignment = NSTextAlignmentCenter;
        self.captionLabel.font = UI_BORAD_LABEL_FONT;
        [bgView addSubview:self.captionLabel];

        // scroll view + hideMeButton for iphone because of small screen
        if(!UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
        {
            self.contentScrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0.0,3.0, frame.size.width, frame.size.height)];
            self.contentScrollView.contentSize = CGSizeMake(frame.size.width, UI_CONTRACT_CARD_HEIGHT*1+UI_CONTRACT_CARD_PADDING*2*1) ;
            self.contentScrollView.bounces = YES;
            self.contentScrollView.clipsToBounds = YES;
            //self.contentScrollView.backgroundColor = [UIColor orangeColor];
            [self.border addSubview:self.contentScrollView];
        }
        else
        {
            self.contentView = [[UIView alloc] initWithFrame:CGRectMake(0.0,0.0, frame.size.width, frame.size.height)];
            //self.contentView.backgroundColor = [UIColor orangeColor];
            [self.border addSubview:self.contentView];
        }

        self.swapBoard = [[SPESwapBoard alloc] initWithFrame:[self getRectForSwapBoard]];
        [self addSubview:self.swapBoard];

        self.hideBoard = [[SPEHideBoard alloc] initWithFrame:[self getRectForHideBoard]];
        [self addSubview:self.hideBoard];

        //---

    }
    return self;
}

- (CGRect)getRectForSwapBoard
{
    return CGRectMake(UI_SWAP_BOARD_WIDTH/2 + (self.bounds.size.width-UI_SWAP_BOARD_WIDTH)/2,
                      self.bounds.size.height - UI_SWAP_BOARD_HEIGHT - UI_SWAP_BOARD_HEIGHT/2,
                      UI_SWAP_BOARD_WIDTH,
                      UI_SWAP_BOARD_HEIGHT
                      );
}

- (CGRect)getRectForHideBoard
{
    return CGRectMake(0,
                      self.bounds.size.height/2 - UI_SWAP_BOARD_HEIGHT - UI_HIDE_BOARD_HEIGHT/2,
                      UI_HIDE_BOARD_WIDTH,
                      UI_HIDE_BOARD_HEIGHT
                      );
}

- (UILabel *)captionLabel
{
    if(!_captionLabel)
    {
        _captionLabel = [[UILabel alloc] initWithFrame:CGRectMake(0,
                                                                  -(UI_BOARD_LABEL_HEIGHT/2),
                                                                  UI_BOARD_LABEL_WIDTH,
                                                                  UI_BOARD_LABEL_HEIGHT)];

        _captionLabel.center = CGPointMake(self.border.center.x, _captionLabel.center.y);
    }
    return _captionLabel;

}

-(void)togglePutAside
{
    [super togglePutAside];
    if(self.isPutAside)
    {
        [self.hideBoard.hideButton setTitle:@"◀︎    " forState:UIControlStateNormal];
    }
    else
    {
        [self.hideBoard.hideButton setTitle:@"▶︎    " forState:UIControlStateNormal];
    }
}
//
//-(BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event
//{
//    NSLog(@"point:%@", NSStringFromCGPoint(point));
//    BOOL ret = [super pointInside:point withEvent:event];
//    NSLog(@"point inside=%d",ret);
//    return ret;
//}

@end
