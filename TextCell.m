//
//  TextCell.m
//  BeONAIR
//
//  Created by Alexander Troitsky on 12.11.2017.
//  Copyright © 2017 shaker@me.com. All rights reserved.
//

#import "TextCell.h"

@interface TextCell ()
@property (nonatomic, strong) UITextView *textView;
@end

@implementation TextCell

- (instancetype) initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]){
        [self initialize];
    }
    return self;
    
}


- (void) initialize
{
    self.backgroundColor = [UIColor clearColor];
    
    if (self.textView == nil) {
        self.textView = [[UITextView alloc] initWithFrame:CGRectMake(0, 0, self.frame.size.width, self.frame.size.height)];
        self.textView.font = [UIFont fontWithName:@"Roboto-Light" size:13];
        self.textView.textColor = [UIColor darkTextColor];
        self.textView.backgroundColor = [UIColor clearColor];
        self.textView.userInteractionEnabled = NO;
        [self addSubview:self.textView];
        [self.textView sizeToFit];
    }
    self.textView.text = self.text;
    
}
- (void) layoutSubviews {
    self.textView.frame = CGRectMake(10, 10, self.frame.size.width-20, self.frame.size.height-20);
}

-(void) setText:(NSString *)text {
    self.textView.text = text;
}

-(void) setCentered:(BOOL)centered {
    if (centered) {
        self.textView.textAlignment = NSTextAlignmentCenter;
        self.textView.font = [UIFont fontWithName:@"Roboto-Medium" size:17];
    }
}

@end
