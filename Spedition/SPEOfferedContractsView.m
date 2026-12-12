//
//  SPEOfferedContractsView.m
//  Spedition
//
//  Created by Hanzzo on 26.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEOfferedContractsView.h"
#import "SPEConstants.h"

@implementation SPEOfferedContractsView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self)
    {
        self.captionLabel.text = R_OFFERINGS;
        [self.deckIcon addSubview:self.deckLabel];
        [self.captionLabel addSubview:self.deckIcon];
        
    }
    return self;
}

-(UIImageView *)deckIcon
{
    if(!_deckIcon)
    {
        _deckIcon = [[UIImageView alloc] initWithFrame:CGRectMake(UI_BOARD_LABEL_WIDTH - 26, 3, 23, 23)];
        [_deckIcon setImage:[UIImage imageNamed:@"card_deck_icon"]];
    }
    return _deckIcon;

}

-(UILabel *)deckLabel
{
    if(!_deckLabel)
    {
        _deckLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 4, 17, 20)];
        [_deckLabel setFont:UI_CONTRACT_FONT8];
        [_deckLabel setTextAlignment:NSTextAlignmentCenter];
        [_deckLabel setText:@"--"];
        //[_deckLabel setBackgroundColor:[[UIColor blueColor] colorWithAlphaComponent:0.3]];
    }
    return _deckLabel;
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    // Drawing code
}
*/

@end
